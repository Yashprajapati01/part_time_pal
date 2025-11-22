import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applicant_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applied_job_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/hirer_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/my_hire_activity.dart';

/// Abstract repository interface for activity-related operations.
///
/// Defines the contract for fetching different types of activities
/// from the data layer. Implementations should handle data fetching
/// from Firestore and map exceptions to failures.
abstract class ActivityRepository {
  /// Fetches all jobs where the user is in the applicants array.
  ///
  /// Returns [Right(List<AppliedJobActivity>)] on success or
  /// [Left(Failure)] on error.
  Future<Either<Failure, List<AppliedJobActivity>>> getAppliedJobs(
    String userId,
  );

  /// Fetches all talents owned by the user where other users are in the hirers array.
  ///
  /// Returns [Right(List<HirerActivity>)] on success or
  /// [Left(Failure)] on error.
  Future<Either<Failure, List<HirerActivity>>> getHirers(String userId);

  /// Fetches all jobs posted by the user along with their applicants.
  ///
  /// Returns [Right(List<ApplicantActivity>)] on success or
  /// [Left(Failure)] on error.
  Future<Either<Failure, List<ApplicantActivity>>> getApplicants(String userId);

  /// Fetches all talents where the user is in the hirers array.
  ///
  /// Returns [Right(List<MyHireActivity>)] on success or
  /// [Left(Failure)] on error.
  Future<Either<Failure, List<MyHireActivity>>> getMyHires(String userId);
}
