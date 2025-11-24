import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/activity_tab.dart';
import 'package:part_time_pal_2/features/dashboard/domain/usecases/get_dashboard_data_usecase.dart';
import 'package:part_time_pal_2/features/dashboard/domain/usecases/save_job_usecase.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/cubit/dashboard_state.dart';

/// Cubit for managing dashboard state
@injectable
class DashboardCubit extends Cubit<DashboardState> {
  final GetDashboardDataUseCase _getDashboardData;
  final SaveJobUseCase _saveJob;

  StreamSubscription? _dashboardSubscription;

  DashboardCubit(this._getDashboardData, this._saveJob)
    : super(const DashboardInitial());

  /// Loads dashboard data for a user
  Future<void> loadDashboard(String userId) async {
    emit(const DashboardLoading());

    final result = await _getDashboardData(userId);

    result.fold(
      (failure) => emit(DashboardError(failure.message)),
      (data) => emit(
        DashboardLoaded(
          data: data,
          earningsVisible: false,
          selectedCategory: 'All',
          selectedActivityTab: ActivityTab.allJobs,
        ),
      ),
    );
  }

  /// Toggles earnings visibility in the UI
  void toggleEarnings() {
    if (state is DashboardLoaded) {
      final currentState = state as DashboardLoaded;
      emit(
        currentState.copyWith(earningsVisible: !currentState.earningsVisible),
      );
    }
  }

  /// Reveals earnings after successful authentication
  void revealEarnings() {
    if (state is DashboardLoaded) {
      final currentState = state as DashboardLoaded;
      emit(currentState.copyWith(earningsVisible: true));
    }
  }

  /// Selects a category for filtering jobs
  void selectCategory(String category) {
    if (state is DashboardLoaded) {
      final currentState = state as DashboardLoaded;
      emit(currentState.copyWith(selectedCategory: category));
    }
  }

  /// Selects an activity tab
  void selectActivityTab(ActivityTab tab) {
    if (state is DashboardLoaded) {
      final currentState = state as DashboardLoaded;
      emit(currentState.copyWith(selectedActivityTab: tab));
    }
  }

  /// Toggles save status for a job
  Future<void> toggleJobSave(String userId, String jobId) async {
    final result = await _saveJob(userId, jobId);

    result.fold(
      (failure) => emit(DashboardError(failure.message)),
      (_) => loadDashboard(userId),
    );
  }

  @override
  Future<void> close() {
    _dashboardSubscription?.cancel();
    return super.close();
  }
}
