import 'package:equatable/equatable.dart';

/// Domain entity representing a geographic location with coordinates.
///
/// This is a pure domain model with no dependencies on external frameworks
/// or data sources. It represents a point on Earth with latitude and longitude.
class LocationEntity extends Equatable {
  /// Latitude in degrees (-90 to 90)
  final double latitude;

  /// Longitude in degrees (-180 to 180)
  final double longitude;

  /// Optional timestamp when the location was captured
  final DateTime? timestamp;

  const LocationEntity({
    required this.latitude,
    required this.longitude,
    this.timestamp,
  }) : assert(
         latitude >= -90 && latitude <= 90,
         'Latitude must be between -90 and 90 degrees',
       ),
       assert(
         longitude >= -180 && longitude <= 180,
         'Longitude must be between -180 and 180 degrees',
       );

  @override
  List<Object?> get props => [latitude, longitude, timestamp];
}
