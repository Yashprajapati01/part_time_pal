import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/activity_entity.dart';
import 'package:part_time_pal_2/features/activity/domain/usecases/get_applicants_usecase.dart';
import 'package:part_time_pal_2/features/activity/domain/usecases/get_applied_jobs_usecase.dart';
import 'package:part_time_pal_2/features/activity/domain/usecases/get_hirers_usecase.dart';
import 'package:part_time_pal_2/features/activity/domain/usecases/get_my_hires_usecase.dart';
import 'package:part_time_pal_2/features/activity/presentation/bloc/activity_event.dart';
import 'package:part_time_pal_2/features/activity/presentation/bloc/activity_state.dart';

/// BLoC for managing activity-related state and business logic.
///
/// Handles all activity operations including loading applied jobs, hirers,
/// applicants, and hired talents. Implements caching to avoid redundant
/// Firestore queries when switching between tabs.
@injectable
class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  final GetAppliedJobsUseCase getAppliedJobsUseCase;
  final GetHirersUseCase getHirersUseCase;
  final GetApplicantsUseCase getApplicantsUseCase;
  final GetMyHiresUseCase getMyHiresUseCase;

  /// Cache to store loaded data and avoid redundant queries
  final Map<ActivityType, dynamic> _cache = {};

  ActivityBloc({
    required this.getAppliedJobsUseCase,
    required this.getHirersUseCase,
    required this.getApplicantsUseCase,
    required this.getMyHiresUseCase,
  }) : super(const ActivityInitial()) {
    on<LoadAppliedJobsRequested>(_onLoadAppliedJobsRequested);
    on<LoadHirersRequested>(_onLoadHirersRequested);
    on<LoadApplicantsRequested>(_onLoadApplicantsRequested);
    on<LoadMyHiresRequested>(_onLoadMyHiresRequested);
    on<RefreshActivityRequested>(_onRefreshActivityRequested);
  }

  Future<void> _onLoadAppliedJobsRequested(
    LoadAppliedJobsRequested event,
    Emitter<ActivityState> emit,
  ) async {
    // Check cache first
    if (_cache.containsKey(ActivityType.appliedJob)) {
      emit(AppliedJobsLoaded(_cache[ActivityType.appliedJob]));
      return;
    }

    emit(const ActivityLoading(ActivityType.appliedJob));

    final result = await getAppliedJobsUseCase(event.userId);

    result.fold(
      (failure) =>
          emit(ActivityError(failure.message, ActivityType.appliedJob)),
      (activities) {
        _cache[ActivityType.appliedJob] = activities;
        emit(AppliedJobsLoaded(activities));
      },
    );
  }

  Future<void> _onLoadHirersRequested(
    LoadHirersRequested event,
    Emitter<ActivityState> emit,
  ) async {
    // Check cache first
    if (_cache.containsKey(ActivityType.hirer)) {
      emit(HirersLoaded(_cache[ActivityType.hirer]));
      return;
    }

    emit(const ActivityLoading(ActivityType.hirer));

    final result = await getHirersUseCase(event.userId);

    result.fold(
      (failure) => emit(ActivityError(failure.message, ActivityType.hirer)),
      (activities) {
        _cache[ActivityType.hirer] = activities;
        emit(HirersLoaded(activities));
      },
    );
  }

  Future<void> _onLoadApplicantsRequested(
    LoadApplicantsRequested event,
    Emitter<ActivityState> emit,
  ) async {
    // Check cache first
    if (_cache.containsKey(ActivityType.applicant)) {
      emit(ApplicantsLoaded(_cache[ActivityType.applicant]));
      return;
    }

    emit(const ActivityLoading(ActivityType.applicant));

    final result = await getApplicantsUseCase(event.userId);

    result.fold(
      (failure) => emit(ActivityError(failure.message, ActivityType.applicant)),
      (activities) {
        _cache[ActivityType.applicant] = activities;
        emit(ApplicantsLoaded(activities));
      },
    );
  }

  Future<void> _onLoadMyHiresRequested(
    LoadMyHiresRequested event,
    Emitter<ActivityState> emit,
  ) async {
    // Check cache first
    if (_cache.containsKey(ActivityType.myHire)) {
      emit(MyHiresLoaded(_cache[ActivityType.myHire]));
      return;
    }

    emit(const ActivityLoading(ActivityType.myHire));

    final result = await getMyHiresUseCase(event.userId);

    result.fold(
      (failure) => emit(ActivityError(failure.message, ActivityType.myHire)),
      (activities) {
        _cache[ActivityType.myHire] = activities;
        emit(MyHiresLoaded(activities));
      },
    );
  }

  Future<void> _onRefreshActivityRequested(
    RefreshActivityRequested event,
    Emitter<ActivityState> emit,
  ) async {
    // Clear cache for the specified type
    _cache.remove(event.type);

    // Dispatch appropriate load event based on type
    switch (event.type) {
      case ActivityType.appliedJob:
        add(LoadAppliedJobsRequested(event.userId));
        break;
      case ActivityType.hirer:
        add(LoadHirersRequested(event.userId));
        break;
      case ActivityType.applicant:
        add(LoadApplicantsRequested(event.userId));
        break;
      case ActivityType.myHire:
        add(LoadMyHiresRequested(event.userId));
        break;
    }
  }
}
