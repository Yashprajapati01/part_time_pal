import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';

/// Abstract repository interface for talent operations.
///
/// This defines the contract for talent-related operations that will be
/// implemented by the data layer. It uses the Either type for functional
/// error handling, returning either a Failure or the expected result.
abstract class TalentRepository {
  /// Creates a new talent profile.
  ///
  /// Returns [Right(TalentEntity)] on success with the created talent including ID,
  /// or [Left(Failure)] on error.
  Future<Either<Failure, TalentEntity>> addTalent(TalentEntity talent);

  /// Updates an existing talent profile.
  ///
  /// Returns [Right(TalentEntity)] on success with the updated talent,
  /// or [Left(Failure)] on error (not found, unauthorized, etc.).
  Future<Either<Failure, TalentEntity>> updateTalent(TalentEntity talent);

  /// Retrieves active talents within a specified radius of a location.
  ///
  /// Parameters:
  /// - [userLocation]: The center point for the search
  /// - [radiusKm]: The search radius in kilometers (default 10km)
  ///
  /// Returns [Right(List<TalentEntity>)] with talents sorted by distance,
  /// or [Left(Failure)] on error.
  Future<Either<Failure, List<TalentEntity>>> getNearbyTalents(
    LocationEntity userLocation,
    double radiusKm,
  );

  /// Retrieves all talents created by a specific user.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the user
  ///
  /// Returns [Right(List<TalentEntity>)] with user's talents (active and inactive),
  /// or [Left(Failure)] on error.
  Future<Either<Failure, List<TalentEntity>>> getUserTalents(String userId);

  /// Toggles the status of a talent profile between active and inactive.
  ///
  /// Parameters:
  /// - [talentId]: The unique identifier of the talent
  /// - [status]: The new status ("active" or "inactive")
  ///
  /// Returns [Right(void)] on success, or [Left(Failure)] on error.
  Future<Either<Failure, void>> toggleTalentStatus(
    String talentId,
    String status,
  );

  /// Retrieves details of a specific talent by ID.
  ///
  /// Parameters:
  /// - [talentId]: The unique identifier of the talent
  ///
  /// Returns [Right(TalentEntity)] with talent details,
  /// or [Left(Failure)] on error (not found, etc.).
  Future<Either<Failure, TalentEntity>> getTalentById(String talentId);

  /// Deletes a talent profile.
  ///
  /// Parameters:
  /// - [talentId]: The unique identifier of the talent
  /// - [userId]: The Firebase Auth UID of the user (for authorization)
  ///
  /// Returns [Right(void)] on success,
  /// or [Left(Failure)] on error (not found, unauthorized, etc.).
  Future<Either<Failure, void>> deleteTalent(String talentId, String userId);

  /// Adds a user to the talent's hirers list.
  ///
  /// Parameters:
  /// - [talentId]: The unique identifier of the talent
  /// - [userId]: The Firebase Auth UID of the user hiring
  ///
  /// Returns [Right(void)] on success,
  /// or [Left(Failure)] on error.
  Future<Either<Failure, void>> hireTalent(String talentId, String userId);
}
