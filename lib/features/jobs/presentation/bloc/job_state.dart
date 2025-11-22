import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';

/// Base class for all job-related states.
sealed class JobState extends Equatable {
  const JobState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any job operations.
class JobInitial extends JobState {
  const JobInitial();
}

/// State indicating a job operation is in progress.
class JobLoading extends JobState {
  const JobLoading();
}

/// State indicating a job was successfully created.
class JobCreated extends JobState {
  final JobEntity job;

  const JobCreated(this.job);

  @override
  List<Object?> get props => [job];
}

/// State indicating a job was successfully updated.
class JobUpdated extends JobState {
  final JobEntity job;

  const JobUpdated(this.job);

  @override
  List<Object?> get props => [job];
}

/// State indicating a job was successfully deleted.
class JobDeleted extends JobState {
  const JobDeleted();
}

/// State indicating a user successfully applied to a job.
class JobApplied extends JobState {
  const JobApplied();
}

/// State indicating jobs were successfully loaded.
class JobsLoaded extends JobState {
  final List<JobEntity> jobs;

  const JobsLoaded(this.jobs);

  @override
  List<Object?> get props => [jobs];
}

/// State indicating job details were successfully loaded.
class JobDetailsLoaded extends JobState {
  final JobEntity job;

  const JobDetailsLoaded(this.job);

  @override
  List<Object?> get props => [job];
}

/// State indicating an error occurred during a job operation.
class JobError extends JobState {
  final String message;

  const JobError(this.message);

  @override
  List<Object?> get props => [message];
}
