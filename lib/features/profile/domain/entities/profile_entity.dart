import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_availability_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_rate_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_rating_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_roles_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_social_links_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/user_verified_entity.dart';

/// Domain entity representing a complete user profile.
class ProfileEntity extends Equatable {
  final String id;
  final String email;
  final String? name;
  final String? phone;
  final String? avatarUrl;
  final String? bio;
  final UserRolesEntity roles;
  final LocationEntity? location;
  final List<String> skills;
  final List<String> categories;
  final List<String> portfolioUrls;
  final UserAvailabilityEntity availability;
  final UserRateEntity rate;
  final UserSocialLinksEntity socialLinks;
  final UserRatingEntity rating;
  final UserVerifiedEntity verified;
  final bool profileCompleted;
  final double? walletBalance;
  final String? fcmToken;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProfileEntity({
    required this.id,
    required this.email,
    this.name,
    this.phone,
    this.avatarUrl,
    this.bio,
    required this.roles,
    this.location,
    this.skills = const [],
    this.categories = const [],
    this.portfolioUrls = const [],
    required this.availability,
    required this.rate,
    required this.socialLinks,
    required this.rating,
    required this.verified,
    this.profileCompleted = false,
    this.walletBalance,
    this.fcmToken,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        phone,
        avatarUrl,
        bio,
        roles,
        location,
        skills,
        categories,
        portfolioUrls,
        availability,
        rate,
        socialLinks,
        rating,
        verified,
        profileCompleted,
        walletBalance,
        fcmToken,
        createdAt,
        updatedAt,
      ];

  ProfileEntity copyWith({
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
    return ProfileEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      roles: roles ?? this.roles,
      location: location ?? this.location,
      skills: skills ?? this.skills,
      categories: categories ?? this.categories,
      portfolioUrls: portfolioUrls ?? this.portfolioUrls,
      availability: availability ?? this.availability,
      rate: rate ?? this.rate,
      socialLinks: socialLinks ?? this.socialLinks,
      rating: rating ?? this.rating,
      verified: verified ?? this.verified,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      walletBalance: walletBalance ?? this.walletBalance,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

