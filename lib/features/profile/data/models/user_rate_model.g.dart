// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_rate_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRateModel _$UserRateModelFromJson(Map<String, dynamic> json) =>
    UserRateModel(
      min: (json['min'] as num?)?.toDouble(),
      max: (json['max'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'INR',
    );

Map<String, dynamic> _$UserRateModelToJson(UserRateModel instance) =>
    <String, dynamic>{
      'min': instance.min,
      'max': instance.max,
      'currency': instance.currency,
    };
