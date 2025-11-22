import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';

/// Base class for all location-related events
sealed class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object?> get props => [];
}

/// Event to request current GPS location from device
class GetCurrentLocationRequested extends LocationEvent {
  const GetCurrentLocationRequested();
}

/// Event when user manually selects a location on the map
class ManualLocationSelected extends LocationEvent {
  final double latitude;
  final double longitude;

  const ManualLocationSelected({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

/// Event to save location to Firestore
class SaveLocationRequested extends LocationEvent {
  final String userId;
  final LocationEntity location;

  const SaveLocationRequested({required this.userId, required this.location});

  @override
  List<Object?> get props => [userId, location];
}

/// Event to load user's saved location from Firestore
class LoadUserLocationRequested extends LocationEvent {
  final String userId;

  const LoadUserLocationRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Event to check if GPS/location services are enabled
class CheckLocationServiceRequested extends LocationEvent {
  const CheckLocationServiceRequested();
}

/// Event to open device location settings
class OpenLocationSettingsRequested extends LocationEvent {
  const OpenLocationSettingsRequested();
}
