import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applied_job_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/repositories/activity_repository.dart';

/// Use case for fetching jobs that the user has applied to.
///
/// This use case retrieves all jobs where the user is listed in the
/// applicants array, allowing students to track their job applications.
@lazySingleton
class GetAppliedJobsUseCase {
  final ActivityRepository repository;

  GetAppliedJobsUseCase(this.repository);

  /// Executes the use case to fetch applied jobs.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the current user
  ///
  /// Returns [Right(List<AppliedJobActivity>)] on success or
  /// [Left(Failure)] on error.
  Future<Either<Failure, List<AppliedJobActivity>>> call(String userId) {
    return repository.getAppliedJobs(userId);
  }
}
