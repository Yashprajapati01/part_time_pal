import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';

part 'location_model.g.dart';

/// Data model for LocationEntity with JSON serialization support.
///
/// This extends the domain entity and adds serialization capabilities
/// for Firestore and JSON operations. Uses snake_case for Firestore fields.
@JsonSerializable(fieldRename: FieldRename.snake)
class LocationModel extends LocationEntity {
  const LocationModel({
    required double latitude,
    required double longitude,
    DateTime? timestamp,
  }) : super(latitude: latitude, longitude: longitude, timestamp: timestamp);

  /// Creates a LocationModel from a LocationEntity
  factory LocationModel.fromEntity(LocationEntity entity) {
    return LocationModel(
      latitude: entity.latitude,
      longitude: entity.longitude,
      timestamp: entity.timestamp,
    );
  }

  /// Creates a LocationModel from JSON
  factory LocationModel.fromJson(Map<String, dynamic> json) =>
      _$LocationModelFromJson(json);

  /// Converts LocationModel to JSON
  Map<String, dynamic> toJson() => _$LocationModelToJson(this);

  /// Creates a LocationModel from Firestore document data
  factory LocationModel.fromFirestore(Map<String, dynamic> data) {
    return LocationModel(
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      timestamp: data['timestamp'] != null
          ? DateTime.parse(data['timestamp'] as String)
          : null,
    );
  }

  /// Converts LocationModel to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      if (timestamp != null) 'timestamp': timestamp!.toIso8601String(),
    };
  }
}
