import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_availability_entity.dart';

part 'user_availability_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class UserAvailabilityModel extends UserAvailabilityEntity {
  const UserAvailabilityModel({
    super.weekdays,
    super.weekends,
    super.calendarEnabled = false,
  });

  factory UserAvailabilityModel.fromJson(Map<String, dynamic> json) =>
      _$UserAvailabilityModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserAvailabilityModelToJson(this);

  factory UserAvailabilityModel.fromFirestore(Map<String, dynamic>? data) {
    if (data == null) {
      return const UserAvailabilityModel();
    }
    return UserAvailabilityModel(
      weekdays: data['weekdays'] as String?,
      weekends: data['weekends'] as String?,
      calendarEnabled: data['calendarEnabled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (weekdays != null) 'weekdays': weekdays,
      if (weekends != null) 'weekends': weekends,
      'calendarEnabled': calendarEnabled,
    };
  }
}

