// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_hire_activity_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MyHireActivityModel _$MyHireActivityModelFromJson(Map<String, dynamic> json) =>
    MyHireActivityModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      talent: TalentModel.fromJson(json['talent'] as Map<String, dynamic>),
      providerUserId: json['provider_user_id'] as String,
      providerName: json['provider_name'] as String,
    );

Map<String, dynamic> _$MyHireActivityModelToJson(
  MyHireActivityModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'timestamp': instance.timestamp.toIso8601String(),
  'provider_user_id': instance.providerUserId,
  'provider_name': instance.providerName,
  'talent': instance.talent.toJson(),
};
