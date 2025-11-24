import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_rate_entity.dart';

part 'user_rate_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class UserRateModel extends UserRateEntity {
  const UserRateModel({
    super.min,
    super.max,
    super.currency = 'INR',
  });

  factory UserRateModel.fromJson(Map<String, dynamic> json) =>
      _$UserRateModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserRateModelToJson(this);

  factory UserRateModel.fromFirestore(Map<String, dynamic>? data) {
    if (data == null) {
      return const UserRateModel();
    }
    return UserRateModel(
      min: (data['min'] as num?)?.toDouble(),
      max: (data['max'] as num?)?.toDouble(),
      currency: data['currency'] as String? ?? 'INR',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (min != null) 'min': min,
      if (max != null) 'max': max,
      'currency': currency,
    };
  }
}

