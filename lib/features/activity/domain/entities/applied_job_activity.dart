import 'package:part_time_pal_2/features/activity/domain/entities/activity_entity.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';

/// Domain entity representing a job that the current user has applied to.
///
/// This activity type is used in the "Applied Jobs" tab to show students
/// all the jobs they have applied to, allowing them to track their applications
/// and initiate conversations with job posters.
class AppliedJobActivity extends ActivityEntity {
  /// The job entity that the user applied to
  final JobEntity job;

  /// User ID of the person who posted the job
  final String posterUserId;

  /// Display name of the person who posted the job
  final String posterName;

  const AppliedJobActivity({
    required super.id,
    required super.userId,
    required super.timestamp,
    required this.job,
    required this.posterUserId,
    required this.posterName,
  }) : super(type: ActivityType.appliedJob);

  @override
  List<Object?> get props => [...super.props, job, posterUserId, posterName];
}
