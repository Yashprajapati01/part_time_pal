import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/location/domain/usecases/get_current_location_usecase.dart';
import 'package:part_time_pal_2/features/location/domain/usecases/get_user_location_usecase.dart';
import 'package:part_time_pal_2/features/location/domain/usecases/save_user_location_usecase.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_event.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_state.dart';

/// BLoC for managing location state and operations.
///
/// Handles GPS location retrieval, manual location selection,
/// saving location to Firestore, and loading saved locations.
@injectable
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final GetCurrentLocationUseCase getCurrentLocationUseCase;
  final SaveUserLocationUseCase saveUserLocationUseCase;
  final GetUserLocationUseCase getUserLocationUseCase;

  LocationBloc(
    this.getCurrentLocationUseCase,
    this.saveUserLocationUseCase,
    this.getUserLocationUseCase,
  ) : super(const LocationInitial()) {
    on<GetCurrentLocationRequested>(_onGetCurrentLocationRequested);
    on<ManualLocationSelected>(_onManualLocationSelected);
    on<SaveLocationRequested>(_onSaveLocationRequested);
    on<LoadUserLocationRequested>(_onLoadUserLocationRequested);
    on<CheckLocationServiceRequested>(_onCheckLocationServiceRequested);
    on<OpenLocationSettingsRequested>(_onOpenLocationSettingsRequested);
  }

  /// Handles request to get current GPS location
  Future<void> _onGetCurrentLocationRequested(
    GetCurrentLocationRequested event,
    Emitter<LocationState> emit,
  ) async {
    emit(const LocationLoading());

    final result = await getCurrentLocationUseCase();

    result.fold(
      (failure) => emit(LocationFailure(failure.message)),
      (location) => emit(LocationLoaded(location)),
    );
  }

  /// Handles manual location selection from map
  Future<void> _onManualLocationSelected(
    ManualLocationSelected event,
    Emitter<LocationState> emit,
  ) async {
    final location = LocationEntity(
      latitude: event.latitude,
      longitude: event.longitude,
      timestamp: DateTime.now(),
    );

    emit(LocationLoaded(location));
  }

  /// Handles request to save location to Firestore
  Future<void> _onSaveLocationRequested(
    SaveLocationRequested event,
    Emitter<LocationState> emit,
  ) async {
    emit(const LocationLoading());

    final result = await saveUserLocationUseCase(event.userId, event.location);

    result.fold((failure) => emit(LocationFailure(failure.message)), (_) {
      // Emit LocationLoaded with the saved location so it's available for use
      emit(LocationLoaded(event.location));
    });
  }

  /// Handles request to load user's saved location
  Future<void> _onLoadUserLocationRequested(
    LoadUserLocationRequested event,
    Emitter<LocationState> emit,
  ) async {
    emit(const LocationLoading());

    final result = await getUserLocationUseCase(event.userId);

    result.fold(
      (failure) => emit(LocationFailure(failure.message)),
      (location) => emit(LocationLoaded(location)),
    );
  }

  /// Handles request to check if location services are enabled
  Future<void> _onCheckLocationServiceRequested(
    CheckLocationServiceRequested event,
    Emitter<LocationState> emit,
  ) async {
    // This will be handled by the UI layer directly calling the service
    // We emit LocationServiceDisabled state when GPS is off
    emit(const LocationServiceDisabled());
  }

  /// Handles request to open location settings
  Future<void> _onOpenLocationSettingsRequested(
    OpenLocationSettingsRequested event,
    Emitter<LocationState> emit,
  ) async {
    // This will be handled by the UI layer directly calling the service
    // The state remains unchanged as we're just opening settings
  }
}
