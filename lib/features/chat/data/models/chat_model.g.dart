// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatModel _$ChatModelFromJson(Map<String, dynamic> json) => ChatModel(
  id: json['id'] as String,
  users: (json['users'] as List<dynamic>).map((e) => e as String).toList(),
  jobId: json['job_id'] as String?,
  talentId: json['talent_id'] as String?,
  lastMessage: json['last_message'] as String,
  lastTimestamp: DateTime.parse(json['last_timestamp'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$ChatModelToJson(ChatModel instance) => <String, dynamic>{
  'id': instance.id,
  'users': instance.users,
  'job_id': instance.jobId,
  'talent_id': instance.talentId,
  'last_message': instance.lastMessage,
  'last_timestamp': instance.lastTimestamp.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};
