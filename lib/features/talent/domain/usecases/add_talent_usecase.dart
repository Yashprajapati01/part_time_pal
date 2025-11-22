import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart';

/// Use case for creating a new talent profile.
///
/// This encapsulates the business logic for adding a talent,
/// including validation of all required fields.
@lazySingleton
class AddTalentUseCase {
  final TalentRepository repository;

  AddTalentUseCase(this.repository);

  /// Executes the use case to add a new talent.
  ///
  /// Validates:
  /// - Category and subCategory are non-empty and <= 50 characters
  /// - Description is between 10-500 characters
  /// - Price range: min >= 0, max >= min
  /// - Availability fields are non-empty
  ///
  /// Returns [Right(TalentEntity)] with created talent on success,
  /// or [Left(ValidationFailure)] if validation fails,
  /// or [Left(ServerFailure)] if creation fails.
  Future<Either<Failure, TalentEntity>> call(TalentEntity talent) async {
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

    // Validate price range (already validated in PriceRangeEntity constructor)
    // But we can add additional business logic here if needed

    // Validate availability
    if (talent.availability.weekdays.isEmpty) {
      return const Left(ValidationFailure('Weekday availability is required'));
    }

    if (talent.availability.weekends.isEmpty) {
      return const Left(ValidationFailure('Weekend availability is required'));
    }

    // All validations passed, call repository
    return await repository.addTalent(talent);
  }
}
