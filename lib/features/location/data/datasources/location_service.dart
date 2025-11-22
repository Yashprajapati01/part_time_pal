import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/features/location/data/models/location_model.dart';

/// Service for interacting with device GPS and location services.
///
/// This handles all platform-specific location operations including
/// permission requests and GPS coordinate retrieval.
abstract class LocationService {
  Future<LocationModel> getCurrentPosition();
  Future<bool> requestPermission();
  Future<bool> checkPermission();
  Future<bool> isLocationServiceEnabled();
  Future<bool> openLocationSettings();
}

@LazySingleton(as: LocationService)
class LocationServiceImpl implements LocationService {
  /// Gets the device's current GPS position with high accuracy.
  ///
  /// Throws [LocationPermissionException] if permission is denied.
  /// Throws [LocationServiceException] if GPS is disabled or unavailable.
  @override
  Future<LocationModel> getCurrentPosition() async {
    // Check if location services are enabled
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationServiceException(
        'Location services are disabled. Please enable GPS.',
      );
    }

    // Check permission status
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw LocationPermissionException(
          'Location permission denied. Please grant permission in settings.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw LocationPermissionException(
        'Location permission permanently denied. Please enable in settings.',
      );
    }

    try {
      // Get current position with high accuracy
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return LocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
        timestamp: position.timestamp,
      );
    } catch (e) {
      throw LocationServiceException(
        'Failed to get current location: ${e.toString()}',
      );
    }
  }

  /// Requests location permission from the user.
  ///
  /// Returns true if permission is granted, false otherwise.
  @override
  Future<bool> requestPermission() async {
    final permission = await Geolocator.requestPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// Checks if location permission is currently granted.
  ///
  /// Returns true if permission is granted, false otherwise.
  @override
  Future<bool> checkPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// Checks if location services (GPS) are enabled on the device.
  ///
  /// Returns true if GPS is enabled, false otherwise.
  @override
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Opens the device's location settings page.
  ///
  /// Returns true if settings were opened successfully, false otherwise.
  @override
  Future<bool> openLocationSettings() async {
    return await Geolocator.openLocationSettings();
  }
}
