import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/jobs/domain/repositories/job_repository.dart';

/// Use case for updating an existing job posting.
///
/// Validates ownership and field constraints before
/// calling the repository to update the job.
@lazySingleton
class UpdateJobUseCase {
  final JobRepository repository;

  UpdateJobUseCase(this.repository);

  /// Executes the use case to update a job.
  ///
  /// Validates:
  /// - Ownership (postedBy matches current user)
  /// - Title is non-empty and <= 100 characters
  /// - Description is non-empty and <= 1000 characters
  /// - Budget is >= 0
  /// - Schedule is non-empty
  /// - Category is non-empty
  ///
  /// Note: postedBy, applicants, and createdAt should be preserved
  /// by the caller. This use case validates the updated fields.
  ///
  /// Returns the updated [JobEntity] on success,
  /// or a [ValidationFailure] or [AuthorizationFailure] on error.
  Future<Either<Failure, JobEntity>> call(
    JobEntity job,
    String currentUserId,
  ) async {
    // Validate ownership
    if (job.postedBy != currentUserId) {
      return const Left(
        AuthorizationFailure("You don't have permission to edit this job"),
      );
    }

    // Validate title
    if (job.title.trim().isEmpty) {
      return const Left(ValidationFailure('Title is required'));
    }
    if (job.title.length > 100) {
      return const Left(
        ValidationFailure('Title must be less than 100 characters'),
      );
    }

    // Validate description
    if (job.description.trim().isEmpty) {
      return const Left(ValidationFailure('Description is required'));
    }
    if (job.description.length > 1000) {
      return const Left(
        ValidationFailure('Description must be less than 1000 characters'),
      );
    }

    // Validate budget
    if (job.budget < 0) {
      return const Left(ValidationFailure('Budget must be a positive number'));
    }

    // Validate schedule
    if (job.schedule.trim().isEmpty) {
      return const Left(ValidationFailure('Schedule is required'));
    }

    // Validate category
    if (job.category.trim().isEmpty) {
      return const Left(ValidationFailure('Category is required'));
    }

    // Call repository to update job
    return repository.updateJob(job);
  }
}
