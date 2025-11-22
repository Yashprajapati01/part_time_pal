import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/activity_entity.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';

/// Information about a single applicant who applied to a job
class ApplicantInfo extends Equatable {
  /// User ID of the applicant
  final String userId;

  /// Display name of the applicant (fetched from users collection)
  final String name;

  /// Timestamp when the user applied to the job
  final DateTime appliedAt;

  const ApplicantInfo({
    required this.userId,
    required this.name,
    required this.appliedAt,
  });

  @override
  List<Object?> get props => [userId, name, appliedAt];
}

/// Domain entity representing a job posted by the current user with its applicants.
///
/// This activity type is used in the "Applicants" tab to show job posters
/// all the users who have applied to their jobs, allowing them to review
/// candidates and communicate with potential hires.
class ApplicantActivity extends ActivityEntity {
  /// The job entity that was posted by the current user
  final JobEntity job;

  /// List of applicants who applied to this job
  final List<ApplicantInfo> applicants;

  const ApplicantActivity({
    required super.id,
    required super.userId,
    required super.timestamp,
    required this.job,
    required this.applicants,
  }) : super(type: ActivityType.applicant);

  @override
  List<Object?> get props => [...super.props, job, applicants];
}
