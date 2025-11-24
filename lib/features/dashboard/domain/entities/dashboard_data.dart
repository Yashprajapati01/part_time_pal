import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/user_profile.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';

/// Domain entity aggregating all dashboard data
class DashboardData extends Equatable {
  final UserProfile userProfile;
  final List<JobEntity> suggestedJobs;
  final List<JobEntity> allJobs;
  final List<JobEntity> ongoingJobs;
  final List<JobEntity> appliedJobs;
  final List<JobEntity> savedJobs;
  final int unreadNotifications;

  const DashboardData({
    required this.userProfile,
    required this.suggestedJobs,
    required this.allJobs,
    required this.ongoingJobs,
    required this.appliedJobs,
    required this.savedJobs,
    required this.unreadNotifications,
  });

  @override
  List<Object?> get props => [
    userProfile,
    suggestedJobs,
    allJobs,
    ongoingJobs,
    appliedJobs,
    savedJobs,
    unreadNotifications,
  ];
}
