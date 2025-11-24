import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/location/data/models/location_model.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_availability_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_rate_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_rating_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_roles_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_social_links_model.dart';
import 'package:part_time_pal_2/features/profile/data/models/user_verified_model.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/profile_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_availability_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_rate_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_rating_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_roles_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_social_links_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_verified_entity.dart';

@JsonSerializable(
  fieldRename: FieldRename.snake,
  explicitToJson: true,
  createFactory: false,
  createToJson: false,
)
class ProfileModel extends ProfileEntity {
  @override
  final LocationModel? location;

  const ProfileModel({
    required super.id,
    required super.email,
    super.name,
    super.phone,
    super.avatarUrl,
    super.bio,
    required super.roles,
    this.location,
    super.skills = const [],
    super.categories = const [],
    super.portfolioUrls = const [],
    required super.availability,
    required super.rate,
    required super.socialLinks,
    required super.rating,
    required super.verified,
    super.profileCompleted = false,
    super.walletBalance,
    super.fcmToken,
    required super.createdAt,
    required super.updatedAt,
  }) : super(location: location);

  // Note: fromJson and toJson are not used since we use fromFirestore/toFirestore
  // Keeping them for potential future use
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    // Manual deserialization if needed
    throw UnimplementedError('Use fromFirestore instead');
  }

  Map<String, dynamic> toJson() {
    // Manual serialization if needed
    throw UnimplementedError('Use toFirestore instead');
  }

  factory ProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('Profile data is null');
    }

    // Get email - if missing, use empty string (will be populated from auth)
    final email = data['email'] as String? ?? '';
    
    return ProfileModel(
      id: doc.id,
      email: email.isEmpty ? doc.id : email, // Fallback to doc ID if email missing
      name: data['name'] as String?,
      phone: data['phone'] as String?,
      avatarUrl: data['avatarUrl'] as String?,
      bio: data['bio'] as String?,
      roles: UserRolesModel.fromFirestore(
        data['roles'] as Map<String, dynamic>?,
      ),
      location: data['location'] != null
          ? LocationModel.fromFirestore(
              data['location'] as Map<String, dynamic>,
            )
          : null,
      skills: (data['skills'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      categories: (data['categories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      portfolioUrls: (data['portfolioUrls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      availability: UserAvailabilityModel.fromFirestore(
        data['availability'] as Map<String, dynamic>?,
      ),
      rate: UserRateModel.fromFirestore(
        data['rate'] as Map<String, dynamic>?,
      ),
      socialLinks: UserSocialLinksModel.fromFirestore(
        data['socialLinks'] as Map<String, dynamic>?,
      ),
      rating: UserRatingModel.fromFirestore(
        data['rating'] as Map<String, dynamic>?,
      ),
      verified: UserVerifiedModel.fromFirestore(
        data['verified'] as Map<String, dynamic>?,
      ),
      profileCompleted: data['profileCompleted'] as bool? ?? false,
      walletBalance: (data['walletBalance'] as num?)?.toDouble(),
      fcmToken: data['fcmToken'] as String?,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ??
          DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (bio != null) 'bio': bio,
      'roles': (roles as UserRolesModel).toFirestore(),
      if (location != null) 'location': (location as LocationModel).toFirestore(),
      'skills': skills,
      'categories': categories,
      'portfolioUrls': portfolioUrls,
      'availability': (availability as UserAvailabilityModel).toFirestore(),
      'rate': (rate as UserRateModel).toFirestore(),
      'socialLinks': (socialLinks as UserSocialLinksModel).toFirestore(),
      'rating': (rating as UserRatingModel).toFirestore(),
      'verified': (verified as UserVerifiedModel).toFirestore(),
      'profileCompleted': profileCompleted,
      if (walletBalance != null) 'walletBalance': walletBalance,
      if (fcmToken != null) 'fcmToken': fcmToken,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  @override
  ProfileModel copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    String? avatarUrl,
    String? bio,
    UserRolesEntity? roles,
    LocationEntity? location,
    List<String>? skills,
    List<String>? categories,
    List<String>? portfolioUrls,
    UserAvailabilityEntity? availability,
    UserRateEntity? rate,
    UserSocialLinksEntity? socialLinks,
    UserRatingEntity? rating,
    UserVerifiedEntity? verified,
    bool? profileCompleted,
    double? walletBalance,
    String? fcmToken,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      roles: (roles ?? this.roles) as UserRolesModel,
      location: (location ?? this.location) as LocationModel?,
      skills: skills ?? this.skills,
      categories: categories ?? this.categories,
      portfolioUrls: portfolioUrls ?? this.portfolioUrls,
      availability: (availability ?? this.availability) as UserAvailabilityModel,
      rate: (rate ?? this.rate) as UserRateModel,
      socialLinks: (socialLinks ?? this.socialLinks) as UserSocialLinksModel,
      rating: (rating ?? this.rating) as UserRatingModel,
      verified: (verified ?? this.verified) as UserVerifiedModel,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      walletBalance: walletBalance ?? this.walletBalance,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

