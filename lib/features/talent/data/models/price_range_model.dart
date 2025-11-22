import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/price_range_entity.dart';

part 'price_range_model.g.dart';

/// Data model for PriceRangeEntity with JSON serialization support.
///
/// This extends the domain entity and adds serialization capabilities
/// for Firestore and JSON operations. Uses snake_case for Firestore fields.
@JsonSerializable(fieldRename: FieldRename.snake)
class PriceRangeModel extends PriceRangeEntity {
  const PriceRangeModel({required double min, required double max})
    : super(min: min, max: max);

  /// Creates a PriceRangeModel from a PriceRangeEntity
  factory PriceRangeModel.fromEntity(PriceRangeEntity entity) {
    return PriceRangeModel(min: entity.min, max: entity.max);
  }

  /// Creates a PriceRangeModel from JSON
  factory PriceRangeModel.fromJson(Map<String, dynamic> json) =>
      _$PriceRangeModelFromJson(json);

  /// Converts PriceRangeModel to JSON
  Map<String, dynamic> toJson() => _$PriceRangeModelToJson(this);
}
