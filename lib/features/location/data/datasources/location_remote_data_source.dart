import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/features/location/data/models/location_model.dart';

/// Remote data source for location operations with Firestore.
///
/// This handles all Firestore operations related to user location data,
/// storing location as a field in the user document.
abstract class LocationRemoteDataSource {
  Future<void> saveLocation(String userId, LocationModel location);
  Future<LocationModel> getLocation(String userId);
}

@LazySingleton(as: LocationRemoteDataSource)
class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  final FirebaseFirestore firestore;

  LocationRemoteDataSourceImpl(this.firestore);

  /// Saves user location to Firestore users/{userId} document.
  ///
  /// Creates the user document if it doesn't exist, or updates it if it does.
  /// Throws [ServerException] if the Firestore operation fails.
  @override
  Future<void> saveLocation(String userId, LocationModel location) async {
    try {
      await firestore.collection('users').doc(userId).set({
        'location': location.toFirestore(),
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to save location: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      throw ServerException('Failed to save location: ${e.toString()}');
    }
  }

  /// Retrieves user location from Firestore users/{userId} document.
  ///
  /// Throws [ServerException] if the document doesn't exist or operation fails.
  @override
  Future<LocationModel> getLocation(String userId) async {
    try {
      final doc = await firestore.collection('users').doc(userId).get();

      if (!doc.exists) {
        throw ServerException('User document not found');
      }

      final data = doc.data();
      if (data == null || data['location'] == null) {
        throw ServerException('Location not set for this user');
      }

      return LocationModel.fromFirestore(
        data['location'] as Map<String, dynamic>,
      );
    } on FirebaseException catch (e) {
      throw ServerException(
        'Failed to get location: ${e.message}',
        code: e.code,
      );
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException('Failed to get location: ${e.toString()}');
    }
  }
}
