import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart';

/// Use case for toggling a talent profile's status.
///
/// This encapsulates the business logic for activating or deactivating
/// a talent profile, with ownership validation.
@lazySingleton
class ToggleTalentStatusUseCase {
  final TalentRepository repository;

  ToggleTalentStatusUseCase(this.repository);

  /// Executes the use case to toggle talent status.
  ///
  /// Parameters:
  /// - [talentId]: The unique identifier of the talent
  /// - [newStatus]: The new status ("active" or "inactive")
  ///
  /// Validates:
  /// - Status must be either "active" or "inactive"
  ///
  /// Returns [Right(void)] on success,
  /// or [Left(ValidationFailure)] if status is invalid,
  /// or [Left(Failure)] on other errors.
  Future<Either<Failure, void>> call(String talentId, String newStatus) async {
    // Validate status value
    if (newStatus != 'active' && newStatus != 'inactive') {
      return const Left(
        ValidationFailure('Status must be either "active" or "inactive"'),
      );
    }

    return await repository.toggleTalentStatus(talentId, newStatus);
  }
}
