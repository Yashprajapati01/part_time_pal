import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/features/jobs/domain/usecases/add_job_usecase.dart';
import 'package:part_time_pal_2/features/jobs/domain/usecases/apply_to_job_usecase.dart';
import 'package:part_time_pal_2/features/jobs/domain/usecases/delete_job_usecase.dart';
import 'package:part_time_pal_2/features/jobs/domain/usecases/get_job_by_id_usecase.dart';
import 'package:part_time_pal_2/features/jobs/domain/usecases/get_nearby_jobs_usecase.dart';
import 'package:part_time_pal_2/features/jobs/domain/usecases/update_job_usecase.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_event.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_state.dart';

/// BLoC for managing job-related state and business logic.
///
/// Handles all job operations including creation, updating, deletion,
/// application, and fetching jobs.
@injectable
class JobBloc extends Bloc<JobEvent, JobState> {
  final AddJobUseCase addJobUseCase;
  final UpdateJobUseCase updateJobUseCase;
  final DeleteJobUseCase deleteJobUseCase;
  final ApplyToJobUseCase applyToJobUseCase;
  final GetNearbyJobsUseCase getNearbyJobsUseCase;
  final GetJobByIdUseCase getJobByIdUseCase;

  JobBloc({
    required this.addJobUseCase,
    required this.updateJobUseCase,
    required this.deleteJobUseCase,
    required this.applyToJobUseCase,
    required this.getNearbyJobsUseCase,
    required this.getJobByIdUseCase,
  }) : super(const JobInitial()) {
    on<AddJobRequested>(_onAddJobRequested);
    on<UpdateJobRequested>(_onUpdateJobRequested);
    on<DeleteJobRequested>(_onDeleteJobRequested);
    on<ApplyToJobRequested>(_onApplyToJobRequested);
    on<LoadNearbyJobsRequested>(_onLoadNearbyJobsRequested);
    on<LoadJobDetailsRequested>(_onLoadJobDetailsRequested);
  }

  Future<void> _onAddJobRequested(
    AddJobRequested event,
    Emitter<JobState> emit,
  ) async {
    emit(const JobLoading());

    final result = await addJobUseCase(event.job);

    result.fold(
      (failure) => emit(JobError(failure.message)),
      (job) => emit(JobCreated(job)),
    );
  }

  Future<void> _onUpdateJobRequested(
    UpdateJobRequested event,
    Emitter<JobState> emit,
  ) async {
    emit(const JobLoading());

    final result = await updateJobUseCase(event.job, event.job.postedBy);

    result.fold(
      (failure) => emit(JobError(failure.message)),
      (job) => emit(JobUpdated(job)),
    );
  }

  Future<void> _onDeleteJobRequested(
    DeleteJobRequested event,
    Emitter<JobState> emit,
  ) async {
    emit(const JobLoading());

    final result = await deleteJobUseCase(event.jobId, event.userId);

    result.fold(
      (failure) => emit(JobError(failure.message)),
      (_) => emit(const JobDeleted()),
    );
  }

  Future<void> _onApplyToJobRequested(
    ApplyToJobRequested event,
    Emitter<JobState> emit,
  ) async {
    emit(const JobLoading());

    final result = await applyToJobUseCase(event.jobId, event.userId);

    result.fold(
      (failure) => emit(JobError(failure.message)),
      (_) => emit(const JobApplied()),
    );
  }

  Future<void> _onLoadNearbyJobsRequested(
    LoadNearbyJobsRequested event,
    Emitter<JobState> emit,
  ) async {
    emit(const JobLoading());

    final result = await getNearbyJobsUseCase(
      event.userLocation,
      radiusKm: event.radiusKm,
    );

    result.fold(
      (failure) => emit(JobError(failure.message)),
      (jobs) => emit(JobsLoaded(jobs)),
    );
  }

  Future<void> _onLoadJobDetailsRequested(
    LoadJobDetailsRequested event,
    Emitter<JobState> emit,
  ) async {
    emit(const JobLoading());

    final result = await getJobByIdUseCase(event.jobId);

    result.fold(
      (failure) => emit(JobError(failure.message)),
      (job) => emit(JobDetailsLoaded(job)),
    );
  }
}
