import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/availability_entity.dart';

part 'availability_model.g.dart';

/// Data model for AvailabilityEntity with JSON serialization support.
///
/// This extends the domain entity and adds serialization capabilities
/// for Firestore and JSON operations. Uses snake_case for Firestore fields.
@JsonSerializable(fieldRename: FieldRename.snake)
class AvailabilityModel extends AvailabilityEntity {
  const AvailabilityModel({required String weekdays, required String weekends})
    : super(weekdays: weekdays, weekends: weekends);

  /// Creates an AvailabilityModel from an AvailabilityEntity
  factory AvailabilityModel.fromEntity(AvailabilityEntity entity) {
    return AvailabilityModel(
      weekdays: entity.weekdays,
      weekends: entity.weekends,
    );
  }

  /// Creates an AvailabilityModel from JSON
  factory AvailabilityModel.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityModelFromJson(json);

  /// Converts AvailabilityModel to JSON
  Map<String, dynamic> toJson() => _$AvailabilityModelToJson(this);
}
