import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';

/// Base class for all location-related states
sealed class LocationState extends Equatable {
  const LocationState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any location operations
class LocationInitial extends LocationState {
  const LocationInitial();
}

/// State when a location operation is in progress
class LocationLoading extends LocationState {
  const LocationLoading();
}

/// State when location has been successfully loaded or selected
class LocationLoaded extends LocationState {
  final LocationEntity location;

  const LocationLoaded(this.location);

  @override
  List<Object?> get props => [location];
}

/// State when location has been successfully saved
class LocationSaved extends LocationState {
  const LocationSaved();
}

/// State when a location operation has failed
class LocationFailure extends LocationState {
  final String message;

  const LocationFailure(this.message);

  @override
  List<Object?> get props => [message];
}

/// State when GPS/location services are disabled
class LocationServiceDisabled extends LocationState {
  const LocationServiceDisabled();
}
