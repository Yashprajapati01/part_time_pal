import 'package:part_time_pal_2/features/dashboard/data/models/user_profile_model.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/dashboard_data.dart';

/// Data model for DashboardData
class DashboardDataModel extends DashboardData {
  const DashboardDataModel({
    required UserProfileModel userProfile,
    required super.suggestedJobs,
    required super.allJobs,
    required super.ongoingJobs,
    required super.appliedJobs,
    required super.savedJobs,
    required super.unreadNotifications,
  }) : super(userProfile: userProfile);

  /// Creates a DashboardDataModel from domain entity
  factory DashboardDataModel.fromEntity(DashboardData entity) {
    return DashboardDataModel(
      userProfile: entity.userProfile is UserProfileModel
          ? entity.userProfile as UserProfileModel
          : UserProfileModel(
              id: entity.userProfile.id,
              name: entity.userProfile.name,
              avatarUrl: entity.userProfile.avatarUrl,
              city: entity.userProfile.city,
              completionPercent: entity.userProfile.completionPercent,
              totalEarnings: entity.userProfile.totalEarnings,
              averageRating: entity.userProfile.averageRating,
              totalReviews: entity.userProfile.totalReviews,
              jobsCompleted: entity.userProfile.jobsCompleted,
              roles: entity.userProfile.roles,
              hideEarnings: entity.userProfile.hideEarnings,
            ),
      suggestedJobs: entity.suggestedJobs,
      allJobs: entity.allJobs,
      ongoingJobs: entity.ongoingJobs,
      appliedJobs: entity.appliedJobs,
      savedJobs: entity.savedJobs,
      unreadNotifications: entity.unreadNotifications,
    );
  }
}
