import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/activity_entity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applicant_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applied_job_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/hirer_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/my_hire_activity.dart';

/// Base class for all activity states.
abstract class ActivityState extends Equatable {
  const ActivityState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any activity is loaded.
class ActivityInitial extends ActivityState {
  const ActivityInitial();
}

/// State indicating that activity data is being loaded.
class ActivityLoading extends ActivityState {
  final ActivityType type;

  const ActivityLoading(this.type);

  @override
  List<Object?> get props => [type];
}

/// State when applied jobs have been successfully loaded.
class AppliedJobsLoaded extends ActivityState {
  final List<AppliedJobActivity> activities;

  const AppliedJobsLoaded(this.activities);

  @override
  List<Object?> get props => [activities];
}

/// State when hirers have been successfully loaded.
class HirersLoaded extends ActivityState {
  final List<HirerActivity> activities;

  const HirersLoaded(this.activities);

  @override
  List<Object?> get props => [activities];
}

/// State when applicants have been successfully loaded.
class ApplicantsLoaded extends ActivityState {
  final List<ApplicantActivity> activities;

  const ApplicantsLoaded(this.activities);

  @override
  List<Object?> get props => [activities];
}

/// State when hired talents have been successfully loaded.
class MyHiresLoaded extends ActivityState {
  final List<MyHireActivity> activities;

  const MyHiresLoaded(this.activities);

  @override
  List<Object?> get props => [activities];
}

/// State when an error occurs while loading activity data.
class ActivityError extends ActivityState {
  final String message;
  final ActivityType type;

  const ActivityError(this.message, this.type);

  @override
  List<Object?> get props => [message, type];
}
