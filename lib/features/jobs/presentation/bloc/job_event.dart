import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';

/// Base class for all job-related events.
sealed class JobEvent extends Equatable {
  const JobEvent();

  @override
  List<Object?> get props => [];
}

/// Event to request adding a new job.
class AddJobRequested extends JobEvent {
  final JobEntity job;

  const AddJobRequested(this.job);

  @override
  List<Object?> get props => [job];
}

/// Event to request updating an existing job.
class UpdateJobRequested extends JobEvent {
  final JobEntity job;

  const UpdateJobRequested(this.job);

  @override
  List<Object?> get props => [job];
}

/// Event to request deleting a job.
class DeleteJobRequested extends JobEvent {
  final String jobId;
  final String userId;

  const DeleteJobRequested({required this.jobId, required this.userId});

  @override
  List<Object?> get props => [jobId, userId];
}

/// Event to request applying to a job.
class ApplyToJobRequested extends JobEvent {
  final String jobId;
  final String userId;

  const ApplyToJobRequested({required this.jobId, required this.userId});

  @override
  List<Object?> get props => [jobId, userId];
}

/// Event to request loading nearby jobs.
class LoadNearbyJobsRequested extends JobEvent {
  final LocationEntity userLocation;
  final double radiusKm;

  const LoadNearbyJobsRequested({
    required this.userLocation,
    this.radiusKm = 10.0,
  });

  @override
  List<Object?> get props => [userLocation, radiusKm];
}

/// Event to request loading job details by ID.
class LoadJobDetailsRequested extends JobEvent {
  final String jobId;

  const LoadJobDetailsRequested(this.jobId);

  @override
  List<Object?> get props => [jobId];
}
