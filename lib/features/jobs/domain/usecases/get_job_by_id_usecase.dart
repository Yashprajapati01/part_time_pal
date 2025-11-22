import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/jobs/domain/repositories/job_repository.dart';

/// Use case for fetching a single job by its ID.
///
/// Used for displaying job details page.
@lazySingleton
class GetJobByIdUseCase {
  final JobRepository repository;

  GetJobByIdUseCase(this.repository);

  /// Executes the use case to get a job by ID.
  ///
  /// Returns the [JobEntity] on success,
  /// or a [NotFoundFailure] if the job doesn't exist.
  Future<Either<Failure, JobEntity>> call(String jobId) async {
    return repository.getJobById(jobId);
  }
}
