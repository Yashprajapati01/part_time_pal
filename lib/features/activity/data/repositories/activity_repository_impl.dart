import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/activity/data/datasources/activity_remote_data_source.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applicant_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applied_job_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/hirer_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/my_hire_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/repositories/activity_repository.dart';

/// Implementation of ActivityRepository.
///
/// Coordinates between the data source and domain layer,
/// mapping exceptions to failures and handling error cases.
@LazySingleton(as: ActivityRepository)
class ActivityRepositoryImpl implements ActivityRepository {
  final ActivityRemoteDataSource dataSource;

  ActivityRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, List<AppliedJobActivity>>> getAppliedJobs(
    String userId,
  ) async {
    try {
      final activities = await dataSource.fetchAppliedJobs(userId);
      return Right(activities);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<HirerActivity>>> getHirers(String userId) async {
    try {
      final activities = await dataSource.fetchHirers(userId);
      return Right(activities);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<ApplicantActivity>>> getApplicants(
    String userId,
  ) async {
    try {
      final activities = await dataSource.fetchApplicants(userId);
      return Right(activities);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<MyHireActivity>>> getMyHires(
    String userId,
  ) async {
    try {
      final activities = await dataSource.fetchMyHires(userId);
      return Right(activities);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }
}
