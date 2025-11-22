import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/location/domain/repositories/location_repository.dart';

/// Use case for retrieving a user's saved location from Firestore.
///
/// This encapsulates the business logic for fetching previously saved
/// location data for a specific user.
@lazySingleton
class GetUserLocationUseCase {
  final LocationRepository repository;

  GetUserLocationUseCase(this.repository);

  /// Executes the use case to get user's saved location.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the user
  ///
  /// Returns [Right(LocationEntity)] with saved coordinates on success,
  /// or [Left(Failure)] on error (not found, network error, etc.).
  Future<Either<Failure, LocationEntity>> call(String userId) async {
    return await repository.getUserLocation(userId);
  }
}
