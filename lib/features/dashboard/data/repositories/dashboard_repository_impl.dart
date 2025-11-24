import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:part_time_pal_2/features/dashboard/data/models/dashboard_data_model.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/activity_tab.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:part_time_pal_2/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';

/// Implementation of DashboardRepository
class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;

  DashboardRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, DashboardData>> getDashboardData(String userId) async {
    try {
      final userProfile = await _remoteDataSource.getUserProfile(userId);
      final suggestedJobs = await _remoteDataSource.getSuggestedJobs(userId, 5);
      final allJobs = await _remoteDataSource.getAllJobs();
      final ongoingJobs = await _remoteDataSource.getOngoingJobs(userId);
      final appliedJobs = await _remoteDataSource.getAppliedJobs(userId);
      final savedJobs = await _remoteDataSource.getSavedJobs(userId);
      final unreadNotifications = await _remoteDataSource
          .getUnreadNotificationCount(userId);

      final dashboardData = DashboardDataModel(
        userProfile: userProfile,
        suggestedJobs: suggestedJobs,
        allJobs: allJobs,
        ongoingJobs: ongoingJobs,
        appliedJobs: appliedJobs,
        savedJobs: savedJobs,
        unreadNotifications: unreadNotifications,
      );

      return Right(dashboardData);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<JobEntity>>> getSuggestedJobs(
    String userId,
    int limit,
  ) async {
    try {
      final jobs = await _remoteDataSource.getSuggestedJobs(userId, limit);
      return Right(jobs);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<JobEntity>>> getJobsByCategory(
    String userId,
    String category,
    ActivityTab activityType,
  ) async {
    try {
      final jobs = await _remoteDataSource.getJobsByCategory(
        userId,
        category,
        activityType,
      );
      return Right(jobs);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> verifyPin(String userId, String pin) async {
    try {
      final isValid = await _remoteDataSource.verifyPin(userId, pin);
      return Right(isValid);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleEarningsVisibility(
    String userId,
    bool hide,
  ) async {
    try {
      await _remoteDataSource.toggleEarningsVisibility(userId, hide);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleSaveJob(
    String userId,
    String jobId,
  ) async {
    try {
      await _remoteDataSource.toggleSaveJob(userId, jobId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadNotificationCount(String userId) async {
    try {
      final count = await _remoteDataSource.getUnreadNotificationCount(userId);
      return Right(count);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, DashboardData>> watchDashboardData(String userId) {
    // For now, return a simple stream that fetches data once
    // In a real implementation, this would use Firestore snapshots
    return Stream.fromFuture(getDashboardData(userId));
  }
}
