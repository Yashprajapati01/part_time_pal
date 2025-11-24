import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/features/profile/data/models/profile_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_availability_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_rate_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_rating_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_roles_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_social_links_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_verified_model.dart';

/// Remote data source for profile operations with Firestore and Storage.
abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile(String userId);
  Future<ProfileModel> updateProfile(String userId, ProfileModel profile);
  Future<String> uploadPortfolioImage(String userId, String filePath);
  Future<void> deletePortfolioImage(String userId, String imageUrl);
  Future<ProfileModel> toggleRole(
    String userId,
    bool isProvider,
    bool isTalent,
  );
}

@LazySingleton(as: ProfileRemoteDataSource)
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  ProfileRemoteDataSourceImpl(this.firestore, this.storage);

  @override
  Future<ProfileModel> getProfile(String userId) async {
    try {
      final doc = await firestore.collection('users').doc(userId).get();

      if (!doc.exists) {
        // Create a default profile if document doesn't exist
        final defaultProfile = ProfileModel(
          id: userId,
          email: '', // Will be populated from auth if needed
          roles: const UserRolesModel(),
          availability: const UserAvailabilityModel(),
          rate: const UserRateModel(),
          socialLinks: const UserSocialLinksModel(),
          rating: const UserRatingModel(),
          verified: const UserVerifiedModel(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        // Save default profile
        await updateProfile(userId, defaultProfile);
        return defaultProfile;
      }

      return ProfileModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to get profile: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to get profile: ${e.toString()}');
    }
  }

  @override
  Future<ProfileModel> updateProfile(
    String userId,
    ProfileModel profile,
  ) async {
    try {
      await firestore.collection('users').doc(userId).set(
            profile.toFirestore(),
            SetOptions(merge: true),
          );

      return profile.copyWith(
        updatedAt: DateTime.now(),
      );
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to update profile: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to update profile: ${e.toString()}');
    }
  }

  @override
  Future<String> uploadPortfolioImage(String userId, String filePath) async {
    try {
      // Verify file exists
      final file = File(filePath);
      if (!await file.exists()) {
        throw ServerException('Image file does not exist at path: $filePath');
      }

      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'portfolio_$timestamp.jpg';
      final ref = storage.ref().child('users/$userId/portfolio/$fileName');

      // Upload file with metadata
      final uploadTask = ref.putFile(
        file,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {
            'uploadedBy': userId,
            'uploadedAt': DateTime.now().toIso8601String(),
          },
        ),
      );

      // Wait for upload to complete and get snapshot
      final snapshot = await uploadTask;
      
      // Check if upload completed successfully
      if (snapshot.state != TaskState.success) {
        throw ServerException(
          'Upload failed with state: ${snapshot.state}',
        );
      }

      // Get download URL
      final downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      String errorMessage = 'Failed to upload image';
      if (e.code == 'object-not-found' || e.code == '-13010') {
        errorMessage = 'Firebase Storage is not configured. Please check your Firebase project settings.';
      } else if (e.code == 'unauthorized') {
        errorMessage = 'You do not have permission to upload images.';
      } else {
        errorMessage = 'Failed to upload image: ${e.message ?? e.code}';
      }
      throw ServerException(
        errorMessage,
        code: e.code,
      );
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to upload image: ${e.toString()}');
    }
  }

  @override
  Future<void> deletePortfolioImage(String userId, String imageUrl) async {
    try {
      final ref = storage.refFromURL(imageUrl);
      await ref.delete();
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to delete image: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to delete image: ${e.toString()}');
    }
  }

  @override
  Future<ProfileModel> toggleRole(
    String userId,
    bool isProvider,
    bool isTalent,
  ) async {
    try {
      final currentProfile = await getProfile(userId);
      final updatedRoles = UserRolesModel(
        isProvider: isProvider,
        isTalent: isTalent,
      );
      final updatedProfile = currentProfile.copyWith(
        roles: updatedRoles,
      );

      return await updateProfile(userId, updatedProfile);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to toggle role: ${e.toString()}');
    }
  }
}

