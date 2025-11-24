// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfileModel _$UserProfileModelFromJson(Map<String, dynamic> json) =>
    UserProfileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      city: json['city'] as String,
      completionPercent: (json['completion_percent'] as num).toInt(),
      totalEarnings: (json['total_earnings'] as num).toDouble(),
      averageRating: (json['average_rating'] as num).toDouble(),
      totalReviews: (json['total_reviews'] as num).toInt(),
      jobsCompleted: (json['jobs_completed'] as num).toInt(),
      roles: (json['roles'] as List<dynamic>).map((e) => e as String).toList(),
      hideEarnings: json['hide_earnings'] as bool,
    );

Map<String, dynamic> _$UserProfileModelToJson(UserProfileModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'avatar_url': instance.avatarUrl,
      'city': instance.city,
      'completion_percent': instance.completionPercent,
      'total_earnings': instance.totalEarnings,
      'average_rating': instance.averageRating,
      'total_reviews': instance.totalReviews,
      'jobs_completed': instance.jobsCompleted,
      'roles': instance.roles,
      'hide_earnings': instance.hideEarnings,
    };
