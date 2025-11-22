import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/talent/domain/usecases/add_talent_usecase.dart';
import 'package:part_time_pal_2/features/talent/domain/usecases/delete_talent_usecase.dart';
import 'package:part_time_pal_2/features/talent/domain/usecases/get_nearby_talents_usecase.dart';
import 'package:part_time_pal_2/features/talent/domain/usecases/get_talent_by_id_usecase.dart';
import 'package:part_time_pal_2/features/talent/domain/usecases/get_user_talents_usecase.dart';
import 'package:part_time_pal_2/features/talent/domain/usecases/hire_talent_usecase.dart';
import 'package:part_time_pal_2/features/talent/domain/usecases/toggle_talent_status_usecase.dart';
import 'package:part_time_pal_2/features/talent/domain/usecases/update_talent_usecase.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_event.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_state.dart';

/// BLoC for managing talent state and operations.
///
/// Handles talent creation, updates, discovery, and status management.
@injectable
class TalentBloc extends Bloc<TalentEvent, TalentState> {
  final AddTalentUseCase addTalentUseCase;
  final UpdateTalentUseCase updateTalentUseCase;
  final GetNearbyTalentsUseCase getNearbyTalentsUseCase;
  final GetUserTalentsUseCase getUserTalentsUseCase;
  final GetTalentByIdUseCase getTalentByIdUseCase;
  final DeleteTalentUseCase deleteTalentUseCase;
  final ToggleTalentStatusUseCase toggleTalentStatusUseCase;
  final HireTalentUseCase hireTalentUseCase;

  TalentBloc(
    this.addTalentUseCase,
    this.updateTalentUseCase,
    this.getNearbyTalentsUseCase,
    this.getUserTalentsUseCase,
    this.getTalentByIdUseCase,
    this.deleteTalentUseCase,
    this.toggleTalentStatusUseCase,
    this.hireTalentUseCase,
  ) : super(const TalentInitial()) {
    on<AddTalentRequested>(_onAddTalentRequested);
    on<UpdateTalentRequested>(_onUpdateTalentRequested);
    on<LoadNearbyTalentsRequested>(_onLoadNearbyTalentsRequested);
    on<LoadUserTalentsRequested>(_onLoadUserTalentsRequested);
    on<LoadTalentDetailsRequested>(_onLoadTalentDetailsRequested);
    on<DeleteTalentRequested>(_onDeleteTalentRequested);
    on<ToggleTalentStatusRequested>(_onToggleTalentStatusRequested);
    on<HireTalentRequested>(_onHireTalentRequested);
  }

  /// Handles request to add a new talent profile
  Future<void> _onAddTalentRequested(
    AddTalentRequested event,
    Emitter<TalentState> emit,
  ) async {
    emit(const TalentLoading());

    final result = await addTalentUseCase(event.talent);

    result.fold(
      (failure) => emit(TalentFailure(_mapFailureToMessage(failure))),
      (talent) => emit(TalentAdded(talent)),
    );
  }

  /// Handles request to update an existing talent profile
  Future<void> _onUpdateTalentRequested(
    UpdateTalentRequested event,
    Emitter<TalentState> emit,
  ) async {
    emit(const TalentLoading());

    // TODO: Get current user ID from AuthBloc or auth service
    final currentUserId = 'current_user_id';

    final result = await updateTalentUseCase(event.talent, currentUserId);

    result.fold(
      (failure) => emit(TalentFailure(_mapFailureToMessage(failure))),
      (talent) => emit(TalentUpdated(talent)),
    );
  }

  /// Handles request to load nearby talents within a radius
  Future<void> _onLoadNearbyTalentsRequested(
    LoadNearbyTalentsRequested event,
    Emitter<TalentState> emit,
  ) async {
    emit(const TalentLoading());

    final result = await getNearbyTalentsUseCase(
      event.userLocation,
      radiusKm: event.radiusKm,
    );

    result.fold(
      (failure) => emit(TalentFailure(_mapFailureToMessage(failure))),
      (talents) => emit(TalentsLoaded(talents)),
    );
  }

  /// Handles request to load all talents for a specific user
  Future<void> _onLoadUserTalentsRequested(
    LoadUserTalentsRequested event,
    Emitter<TalentState> emit,
  ) async {
    emit(const TalentLoading());

    final result = await getUserTalentsUseCase(event.userId);

    result.fold(
      (failure) => emit(TalentFailure(_mapFailureToMessage(failure))),
      (talents) => emit(TalentsLoaded(talents)),
    );
  }

  /// Handles request to toggle a talent's status
  ///
  /// After successfully toggling status, reloads the user's talents
  /// to reflect the change in the UI.
  Future<void> _onToggleTalentStatusRequested(
    ToggleTalentStatusRequested event,
    Emitter<TalentState> emit,
  ) async {
    emit(const TalentLoading());

    final result = await toggleTalentStatusUseCase(
      event.talentId,
      event.newStatus,
    );

    result.fold(
      (failure) => emit(TalentFailure(_mapFailureToMessage(failure))),
      (_) {
        // Status toggled successfully
        // Note: The UI should reload talents after this state
        emit(const TalentInitial());
      },
    );
  }

  /// Handles request to load details of a specific talent
  Future<void> _onLoadTalentDetailsRequested(
    LoadTalentDetailsRequested event,
    Emitter<TalentState> emit,
  ) async {
    emit(const TalentLoading());

    final result = await getTalentByIdUseCase(event.talentId);

    result.fold(
      (failure) => emit(TalentFailure(_mapFailureToMessage(failure))),
      (talent) => emit(TalentDetailsLoaded(talent)),
    );
  }

  /// Handles request to delete a talent profile
  Future<void> _onDeleteTalentRequested(
    DeleteTalentRequested event,
    Emitter<TalentState> emit,
  ) async {
    emit(const TalentLoading());

    final result = await deleteTalentUseCase(event.talentId, event.userId);

    result.fold(
      (failure) => emit(TalentFailure(_mapFailureToMessage(failure))),
      (_) => emit(const TalentDeleted()),
    );
  }

  /// Handles request to hire/contact a talent
  Future<void> _onHireTalentRequested(
    HireTalentRequested event,
    Emitter<TalentState> emit,
  ) async {
    emit(const TalentLoading());

    final result = await hireTalentUseCase(event.talentId, event.userId);

    result.fold(
      (failure) => emit(TalentFailure(_mapFailureToMessage(failure))),
      (_) => emit(const TalentHired()),
    );
  }

  /// Maps domain failures to user-friendly error messages
  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case const (ServerFailure):
        return 'Server error. Please try again later.';
      case const (NetworkFailure):
        return 'No internet connection. Please check your network.';
      case const (ValidationFailure):
        return failure.message;
      case const (AuthorizationFailure):
        return failure.message;
      case const (PermissionFailure):
        return 'Permission denied. Please grant necessary permissions.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}
