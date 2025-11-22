import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applicant_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/repositories/activity_repository.dart';

/// Use case for fetching applicants who applied to the current user's jobs.
///
/// This use case retrieves all jobs posted by the user along with the list
/// of applicants, allowing job posters to review candidates and communicate
/// with potential hires.
@lazySingleton
class GetApplicantsUseCase {
  final ActivityRepository repository;

  GetApplicantsUseCase(this.repository);

  /// Executes the use case to fetch applicants.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the current user
  ///
  /// Returns [Right(List<ApplicantActivity>)] on success or
  /// [Left(Failure)] on error.
  Future<Either<Failure, List<ApplicantActivity>>> call(String userId) {
    return repository.getApplicants(userId);
  }
}
