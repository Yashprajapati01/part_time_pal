// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_availability_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserAvailabilityModel _$UserAvailabilityModelFromJson(
  Map<String, dynamic> json,
) => UserAvailabilityModel(
  weekdays: json['weekdays'] as String?,
  weekends: json['weekends'] as String?,
  calendarEnabled: json['calendar_enabled'] as bool? ?? false,
);

Map<String, dynamic> _$UserAvailabilityModelToJson(
  UserAvailabilityModel instance,
) => <String, dynamic>{
  'weekdays': instance.weekdays,
  'weekends': instance.weekends,
  'calendar_enabled': instance.calendarEnabled,
};
