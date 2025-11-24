import 'package:equatable/equatable.dart';

/// Domain entity representing a user's profile information for the dashboard
class UserProfile extends Equatable {
  final String id;
  final String name;
  final String? avatarUrl;
  final String city;
  final int completionPercent;
  final double totalEarnings;
  final double averageRating;
  final int totalReviews;
  final int jobsCompleted;
  final List<String> roles;
  final bool hideEarnings;

  const UserProfile({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.city,
    required this.completionPercent,
    required this.totalEarnings,
    required this.averageRating,
    required this.totalReviews,
    required this.jobsCompleted,
    required this.roles,
    required this.hideEarnings,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    avatarUrl,
    city,
    completionPercent,
    totalEarnings,
    averageRating,
    totalReviews,
    jobsCompleted,
    roles,
    hideEarnings,
  ];
}
