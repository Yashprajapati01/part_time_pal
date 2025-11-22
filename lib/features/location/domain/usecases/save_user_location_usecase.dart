import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/location/domain/repositories/location_repository.dart';

/// Use case for saving a user's location to Firestore.
///
/// This encapsulates the business logic for persisting location data,
/// including validation of coordinates.
@lazySingleton
class SaveUserLocationUseCase {
  final LocationRepository repository;

  SaveUserLocationUseCase(this.repository);

  /// Executes the use case to save user location.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the user
  /// - [location]: The LocationEntity to save
  ///
  /// Returns [Right(void)] on success, or [Left(Failure)] on error.
  Future<Either<Failure, void>> call(
    String userId,
    LocationEntity location,
  ) async {
    // Validation is already done in LocationEntity constructor
    // Additional business logic can be added here if needed
    return await repository.saveUserLocation(userId, location);
  }
}
