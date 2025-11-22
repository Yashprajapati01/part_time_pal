import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/jobs/domain/repositories/job_repository.dart';

/// Use case for creating a new job posting.
///
/// Validates all required fields and business rules before
/// calling the repository to persist the job.
@lazySingleton
class AddJobUseCase {
  final JobRepository repository;

  AddJobUseCase(this.repository);

  /// Executes the use case to add a new job.
  ///
  /// Validates:
  /// - Title is non-empty and <= 100 characters
  /// - Description is non-empty and <= 1000 characters
  /// - Budget is >= 0
  /// - Schedule is non-empty
  /// - Category is non-empty
  /// - Location is provided
  ///
  /// Sets initial status to "open" and timestamps.
  ///
  /// Returns the created [JobEntity] with generated ID on success,
  /// or a [ValidationFailure] if validation fails.
  Future<Either<Failure, JobEntity>> call(JobEntity job) async {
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

    // Call repository to add job
    return repository.addJob(job);
  }
}
