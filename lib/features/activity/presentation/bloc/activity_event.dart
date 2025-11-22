import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/activity_entity.dart';

/// Base class for all activity events.
abstract class ActivityEvent extends Equatable {
  const ActivityEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load applied jobs for a user.
class LoadAppliedJobsRequested extends ActivityEvent {
  final String userId;

  const LoadAppliedJobsRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Event to load hirers for a user's talents.
class LoadHirersRequested extends ActivityEvent {
  final String userId;

  const LoadHirersRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Event to load applicants for a user's jobs.
class LoadApplicantsRequested extends ActivityEvent {
  final String userId;

  const LoadApplicantsRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Event to load talents hired by the user.
class LoadMyHiresRequested extends ActivityEvent {
  final String userId;

  const LoadMyHiresRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Event to refresh activity data for a specific type.
class RefreshActivityRequested extends ActivityEvent {
  final ActivityType type;
  final String userId;

  const RefreshActivityRequested(this.type, this.userId);

  @override
  List<Object?> get props => [type, userId];
}
