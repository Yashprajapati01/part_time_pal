import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart';

/// Use case for updating an existing talent profile.
///
/// This encapsulates the business logic for updating a talent,
/// including ownership validation and field validation.
@lazySingleton
class UpdateTalentUseCase {
  final TalentRepository repository;

  UpdateTalentUseCase(this.repository);

  /// Executes the use case to update a talent.
  ///
  /// Parameters:
  /// - [talent]: The talent entity with updated values
  /// - [currentUserId]: The ID of the user making the update
  ///
  /// Validates:
  /// - Ownership: talent.userId must match currentUserId
  /// - Same validation rules as AddTalentUseCase
  ///
  /// Returns [Right(TalentEntity)] with updated talent on success,
  /// or [Left(AuthorizationFailure)] if user doesn't own the talent,
  /// or [Left(ValidationFailure)] if validation fails,
  /// or [Left(ServerFailure)] if update fails.
  Future<Either<Failure, TalentEntity>> call(
    TalentEntity talent,
    String currentUserId,
  ) async {
    // Validate ownership
    if (talent.userId != currentUserId) {
      return const Left(
        AuthorizationFailure('You can only edit your own talents'),
      );
    }

    // Validate category
    if (talent.category.isEmpty || talent.category.length > 50) {
      return const Left(
        ValidationFailure('Category must be between 1-50 characters'),
      );
    }

    // Validate subCategory
    if (talent.subCategory.isEmpty || talent.subCategory.length > 50) {
      return const Left(
        ValidationFailure('Sub-category must be between 1-50 characters'),
      );
    }

    // Validate description
    if (talent.description.length < 10 || talent.description.length > 500) {
      return const Left(
        ValidationFailure('Description must be between 10-500 characters'),
      );
    }

    // Validate availability
    if (talent.availability.weekdays.isEmpty) {
      return const Left(ValidationFailure('Weekday availability is required'));
    }

    if (talent.availability.weekends.isEmpty) {
      return const Left(ValidationFailure('Weekend availability is required'));
    }

    // All validations passed, call repository
    return await repository.updateTalent(talent);
  }
}
