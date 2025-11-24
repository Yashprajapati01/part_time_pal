import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/activity_tab.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';

/// Abstract repository interface for dashboard data operations
abstract class DashboardRepository {
  /// Fetches complete dashboard data including user profile and stats
  Future<Either<Failure, DashboardData>> getDashboardData(String userId);

  /// Fetches suggested jobs based on user profile
  Future<Either<Failure, List<JobEntity>>> getSuggestedJobs(
    String userId,
    int limit,
  );

  /// Fetches jobs by category and activity type
  Future<Either<Failure, List<JobEntity>>> getJobsByCategory(
    String userId,
    String category,
    ActivityTab activityType,
  );

  /// Verifies user PIN for earnings unlock
  Future<Either<Failure, bool>> verifyPin(String userId, String pin);

  /// Toggles earnings visibility preference
  Future<Either<Failure, void>> toggleEarningsVisibility(
    String userId,
    bool hide,
  );

  /// Saves or unsaves a job
  Future<Either<Failure, void>> toggleSaveJob(String userId, String jobId);

  /// Gets unread notification count
  Future<Either<Failure, int>> getUnreadNotificationCount(String userId);

  /// Listens to real-time dashboard updates
  Stream<Either<Failure, DashboardData>> watchDashboardData(String userId);
}
