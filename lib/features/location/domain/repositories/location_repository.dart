import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';

/// Abstract repository interface for location operations.
///
/// This defines the contract for location-related operations that will be
/// implemented by the data layer. It uses the Either type for functional
/// error handling, returning either a Failure or the expected result.
abstract class LocationRepository {
  /// Retrieves the device's current GPS location.
  ///
  /// Returns [Right(LocationEntity)] on success with current coordinates,
  /// or [Left(Failure)] on error (permission denied, GPS disabled, etc.).
  Future<Either<Failure, LocationEntity>> getCurrentLocation();

  /// Saves the user's location to Firestore.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the user
  /// - [location]: The LocationEntity to save
  ///
  /// Returns [Right(void)] on success, or [Left(Failure)] on error.
  Future<Either<Failure, void>> saveUserLocation(
    String userId,
    LocationEntity location,
  );

  /// Retrieves the user's saved location from Firestore.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the user
  ///
  /// Returns [Right(LocationEntity)] on success with saved coordinates,
  /// or [Left(Failure)] on error (not found, network error, etc.).
  Future<Either<Failure, LocationEntity>> getUserLocation(String userId);
}
