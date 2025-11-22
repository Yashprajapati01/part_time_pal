// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hirer_activity_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HirerActivityModel _$HirerActivityModelFromJson(Map<String, dynamic> json) =>
    HirerActivityModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      talent: TalentModel.fromJson(json['talent'] as Map<String, dynamic>),
      hirerUserId: json['hirer_user_id'] as String,
      hirerName: json['hirer_name'] as String,
    );

Map<String, dynamic> _$HirerActivityModelToJson(HirerActivityModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'timestamp': instance.timestamp.toIso8601String(),
      'hirer_user_id': instance.hirerUserId,
      'hirer_name': instance.hirerName,
      'talent': instance.talent.toJson(),
    };
