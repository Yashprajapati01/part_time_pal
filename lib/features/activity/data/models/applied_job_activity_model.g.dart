// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'applied_job_activity_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppliedJobActivityModel _$AppliedJobActivityModelFromJson(
  Map<String, dynamic> json,
) => AppliedJobActivityModel(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  timestamp: DateTime.parse(json['timestamp'] as String),
  job: JobModel.fromJson(json['job'] as Map<String, dynamic>),
  posterUserId: json['poster_user_id'] as String,
  posterName: json['poster_name'] as String,
);

Map<String, dynamic> _$AppliedJobActivityModelToJson(
  AppliedJobActivityModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'timestamp': instance.timestamp.toIso8601String(),
  'poster_user_id': instance.posterUserId,
  'poster_name': instance.posterName,
  'job': instance.job.toJson(),
};
