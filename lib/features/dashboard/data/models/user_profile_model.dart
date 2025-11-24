import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/user_profile.dart';

part 'user_profile_model.g.dart';

/// Data model for UserProfile with JSON serialization support
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.name,
    super.avatarUrl,
    required super.city,
    required super.completionPercent,
    required super.totalEarnings,
    required super.averageRating,
    required super.totalReviews,
    required super.jobsCompleted,
    required super.roles,
    required super.hideEarnings,
  });

  /// Creates a UserProfileModel from JSON
  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      _$UserProfileModelFromJson(json);

  /// Converts UserProfileModel to JSON
  Map<String, dynamic> toJson() => _$UserProfileModelToJson(this);

  /// Creates a UserProfileModel from Firestore document
  factory UserProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    if (data == null) {
      throw Exception('User document data is null');
    }

    // Safely extract nested maps
    Map<String, dynamic>? location;
    if (data['location'] != null && data['location'] is Map) {
      location = Map<String, dynamic>.from(data['location'] as Map);
    }

    Map<String, dynamic>? rating;
    if (data['rating'] != null && data['rating'] is Map) {
      rating = Map<String, dynamic>.from(data['rating'] as Map);
    }

    Map<String, dynamic>? preferences;
    if (data['preferences'] != null && data['preferences'] is Map) {
      preferences = Map<String, dynamic>.from(data['preferences'] as Map);
    }

    // Safely extract roles list
    List<String> roles = [];
    if (data['roles'] != null) {
      if (data['roles'] is List) {
        roles = List<String>.from(data['roles'] as List);
      }
    }

    return UserProfileModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      avatarUrl: data['avatar_url'] as String?,
      city: location?['city'] as String? ?? 'Unknown',
      completionPercent: (data['completion_percent'] as num?)?.toInt() ?? 0,
      totalEarnings: (data['total_earnings'] as num?)?.toDouble() ?? 0.0,
      averageRating: (rating?['average'] as num?)?.toDouble() ?? 0.0,
      totalReviews: (rating?['total_reviews'] as num?)?.toInt() ?? 0,
      jobsCompleted: (data['jobs_completed'] as num?)?.toInt() ?? 0,
      roles: roles,
      hideEarnings: preferences?['hide_earnings'] as bool? ?? true,
    );
  }

  /// Converts UserProfileModel to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'avatar_url': avatarUrl,
      'location': {'city': city},
      'completion_percent': completionPercent,
      'total_earnings': totalEarnings,
      'rating': {'average': averageRating, 'total_reviews': totalReviews},
      'jobs_completed': jobsCompleted,
      'roles': roles,
      'preferences': {'hide_earnings': hideEarnings},
    };
  }
}
