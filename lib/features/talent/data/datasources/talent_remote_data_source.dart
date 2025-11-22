import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/features/talent/data/models/talent_model.dart';

/// Remote data source for talent operations with Firestore.
///
/// This handles all Firestore CRUD operations for talent profiles,
/// including queries for active talents and user-specific talents.
abstract class TalentRemoteDataSource {
  Future<TalentModel> addTalent(TalentModel talent);
  Future<TalentModel> updateTalent(TalentModel talent);
  Future<List<TalentModel>> getAllActiveTalents();
  Future<List<TalentModel>> getUserTalents(String userId);
  Future<void> updateTalentStatus(String talentId, String status);
  Future<TalentModel> getTalentById(String talentId);
  Future<void> deleteTalent(String talentId, String userId);
  Future<void> hireTalent(String talentId, String userId);
}

@LazySingleton(as: TalentRemoteDataSource)
class TalentRemoteDataSourceImpl implements TalentRemoteDataSource {
  final FirebaseFirestore firestore;

  TalentRemoteDataSourceImpl(this.firestore);

  @override
  Future<TalentModel> addTalent(TalentModel talent) async {
    try {
      final docRef = await firestore
          .collection('talents')
          .add(talent.toFirestore());

      // Return the talent with the generated ID
      return TalentModel(
        id: docRef.id,
        userId: talent.userId,
        category: talent.category,
        subCategory: talent.subCategory,
        description: talent.description,
        availability: talent.availability,
        priceRange: talent.priceRange,
        location: talent.location,
        mediaUrls: talent.mediaUrls,
        hirers: talent.hirers,
        status: talent.status,
        createdAt: talent.createdAt,
      );
    } on FirebaseException catch (e) {
      throw ServerException('Failed to add talent: ${e.message}', code: e.code);
    } catch (e) {
      throw ServerException('Failed to add talent: ${e.toString()}');
    }
  }

  @override
  Future<TalentModel> updateTalent(TalentModel talent) async {
    try {
      await firestore.collection('talents').doc(talent.id).update({
        'category': talent.category,
        'sub_category': talent.subCategory,
        'description': talent.description,
        'availability': talent.availability.toJson(),
        'price_range': talent.priceRange.toJson(),
        'location': talent.location.toJson(),
        'media_urls': talent.mediaUrls,
        // Note: user_id, status, and created_at are NOT updated
      });

      return talent;
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to update talent: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to update talent: ${e.toString()}');
    }
  }

  @override
  Future<List<TalentModel>> getAllActiveTalents() async {
    try {
      final querySnapshot = await firestore
          .collection('talents')
          .where('status', isEqualTo: 'active')
          .get();

      return querySnapshot.docs
          .map((doc) => TalentModel.fromFirestore(doc))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to get active talents: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to get active talents: ${e.toString()}');
    }
  }

  @override
  Future<List<TalentModel>> getUserTalents(String userId) async {
    try {
      final querySnapshot = await firestore
          .collection('talents')
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => TalentModel.fromFirestore(doc))
          .toList();
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to get user talents: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to get user talents: ${e.toString()}');
    }
  }

  @override
  Future<void> updateTalentStatus(String talentId, String status) async {
    try {
      await firestore.collection('talents').doc(talentId).update({
        'status': status,
      });
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to update talent status: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to update talent status: ${e.toString()}');
    }
  }

  @override
  Future<TalentModel> getTalentById(String talentId) async {
    try {
      final docSnapshot = await firestore
          .collection('talents')
          .doc(talentId)
          .get();

      if (!docSnapshot.exists) {
        throw ServerException('Talent not found', code: 'not-found');
      }

      return TalentModel.fromFirestore(docSnapshot);
    } on FirebaseException catch (e) {
      throw ServerException('Failed to get talent: ${e.message}', code: e.code);
    } catch (e) {
      throw ServerException('Failed to get talent: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteTalent(String talentId, String userId) async {
    try {
      // First verify the talent belongs to the user
      final docSnapshot = await firestore
          .collection('talents')
          .doc(talentId)
          .get();

      if (!docSnapshot.exists) {
        throw ServerException('Talent not found', code: 'not-found');
      }

      final data = docSnapshot.data();
      if (data?['user_id'] != userId) {
        throw ServerException(
          'Unauthorized: You can only delete your own talents',
          code: 'unauthorized',
        );
      }

      // Delete the talent
      await firestore.collection('talents').doc(talentId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to delete talent: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to delete talent: ${e.toString()}');
    }
  }

  @override
  Future<void> hireTalent(String talentId, String userId) async {
    try {
      await firestore.collection('talents').doc(talentId).update({
        'hirers': FieldValue.arrayUnion([userId]),
      });
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to hire talent: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to hire talent: ${e.toString()}');
    }
  }
}
