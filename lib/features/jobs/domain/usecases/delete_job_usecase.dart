import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/jobs/domain/repositories/job_repository.dart';

/// Use case for deleting a job posting.
///
/// Validates ownership before calling the repository to delete the job.
@lazySingleton
class DeleteJobUseCase {
  final JobRepository repository;

  DeleteJobUseCase(this.repository);

  /// Executes the use case to delete a job.
  ///
  /// The repository will validate ownership by checking if the
  /// [userId] matches the job's postedBy field.
  ///
  /// Returns void on success,
  /// or an [AuthorizationFailure] if user is not the owner.
  Future<Either<Failure, void>> call(String jobId, String userId) async {
    return repository.deleteJob(jobId, userId);
  }
}
