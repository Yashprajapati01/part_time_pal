import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/activity_tab.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/dashboard_data.dart';

/// Base class for dashboard states
abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any data is loaded
class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

/// State while dashboard data is being loaded
class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// State when dashboard data is successfully loaded
class DashboardLoaded extends DashboardState {
  final DashboardData data;
  final bool earningsVisible;
  final String selectedCategory;
  final ActivityTab selectedActivityTab;

  const DashboardLoaded({
    required this.data,
    required this.earningsVisible,
    required this.selectedCategory,
    required this.selectedActivityTab,
  });

  @override
  List<Object?> get props => [
    data,
    earningsVisible,
    selectedCategory,
    selectedActivityTab,
  ];

  DashboardLoaded copyWith({
    DashboardData? data,
    bool? earningsVisible,
    String? selectedCategory,
    ActivityTab? selectedActivityTab,
  }) {
    return DashboardLoaded(
      data: data ?? this.data,
      earningsVisible: earningsVisible ?? this.earningsVisible,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedActivityTab: selectedActivityTab ?? this.selectedActivityTab,
    );
  }
}

/// State when an error occurs loading dashboard data
class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}

/// State when PIN verification fails
class DashboardPinError extends DashboardState {
  final String message;

  const DashboardPinError(this.message);

  @override
  List<Object?> get props => [message];
}
