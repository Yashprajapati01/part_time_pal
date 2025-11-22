// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'applicant_activity_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApplicantInfoModel _$ApplicantInfoModelFromJson(Map<String, dynamic> json) =>
    ApplicantInfoModel(
      userId: json['user_id'] as String,
      name: json['name'] as String,
      appliedAt: DateTime.parse(json['applied_at'] as String),
    );

Map<String, dynamic> _$ApplicantInfoModelToJson(ApplicantInfoModel instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'name': instance.name,
      'applied_at': instance.appliedAt.toIso8601String(),
    };

ApplicantActivityModel _$ApplicantActivityModelFromJson(
  Map<String, dynamic> json,
) => ApplicantActivityModel(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  timestamp: DateTime.parse(json['timestamp'] as String),
  job: JobModel.fromJson(json['job'] as Map<String, dynamic>),
  applicants: (json['applicants'] as List<dynamic>)
      .map((e) => ApplicantInfoModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ApplicantActivityModelToJson(
  ApplicantActivityModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'timestamp': instance.timestamp.toIso8601String(),
  'job': instance.job.toJson(),
  'applicants': instance.applicants.map((e) => e.toJson()).toList(),
};
