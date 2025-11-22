// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JobModel _$JobModelFromJson(Map<String, dynamic> json) => JobModel(
  id: json['id'] as String,
  postedBy: json['posted_by'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  budget: (json['budget'] as num).toDouble(),
  negotiable: json['negotiable'] as bool,
  schedule: json['schedule'] as String,
  category: json['category'] as String,
  location: LocationModel.fromJson(json['location'] as Map<String, dynamic>),
  applicants: (json['applicants'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  status: json['status'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$JobModelToJson(JobModel instance) => <String, dynamic>{
  'id': instance.id,
  'posted_by': instance.postedBy,
  'title': instance.title,
  'description': instance.description,
  'budget': instance.budget,
  'negotiable': instance.negotiable,
  'schedule': instance.schedule,
  'category': instance.category,
  'applicants': instance.applicants,
  'status': instance.status,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'location': instance.location.toJson(),
};
