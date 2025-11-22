import 'dart:math';

/// Utility class for calculating distances between geographic coordinates
/// using the Haversine formula.
class DistanceCalculator {
  /// Earth's radius in kilometers
  static const double earthRadiusKm = 6371.0;

  /// Calculates the great-circle distance between two points on Earth
  /// using the Haversine formula.
  ///
  /// Parameters:
  /// - [lat1]: Latitude of the first point in degrees
  /// - [lon1]: Longitude of the first point in degrees
  /// - [lat2]: Latitude of the second point in degrees
  /// - [lon2]: Longitude of the second point in degrees
  ///
  /// Returns: Distance in kilometers as a double
  static double haversine(double lat1, double lon1, double lat2, double lon2) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusKm * c;
  }

  /// Converts degrees to radians
  static double _toRadians(double degrees) {
    return degrees * pi / 180;
  }
}
