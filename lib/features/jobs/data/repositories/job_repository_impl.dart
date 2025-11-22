import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/core/utils/distance_calculator.dart';
import 'package:part_time_pal_2/features/jobs/data/datasources/job_remote_data_source.dart';
import 'package:part_time_pal_2/features/jobs/data/models/job_model.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/jobs/domain/repositories/job_repository.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';

/// Implementation of JobRepository.
///
/// Coordinates between the data source and domain layer,
/// applying business logic like distance filtering and ownership validation.
@LazySingleton(as: JobRepository)
class JobRepositoryImpl implements JobRepository {
  final JobRemoteDataSource dataSource;

  JobRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, JobEntity>> addJob(JobEntity job) async {
    try {
      final jobModel = JobModel.fromEntity(job);
      final now = DateTime.now();

      // Set initial status and timestamps
      final jobToCreate = jobModel.copyWith(
        status: 'open',
        createdAt: now,
        updatedAt: now,
        applicants: [],
      );

      final createdJob = await dataSource.createJob(jobToCreate);
      return Right(createdJob);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, JobEntity>> updateJob(JobEntity job) async {
    try {
      final jobModel = JobModel.fromEntity(job);

      // Update the updatedAt timestamp
      final jobToUpdate = jobModel.copyWith(updatedAt: DateTime.now());

      final updatedJob = await dataSource.updateJob(jobToUpdate);
      return Right(updatedJob);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteJob(String jobId, String userId) async {
    try {
      // Fetch job to validate ownership
      final job = await dataSource.fetchJobById(jobId);

      if (job.postedBy != userId) {
        return const Left(
          AuthorizationFailure("You don't have permission to delete this job"),
        );
      }

      await dataSource.deleteJob(jobId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> applyToJob(String jobId, String userId) async {
    try {
      // Fetch job to validate
      final job = await dataSource.fetchJobById(jobId);

      // Validate user is not the owner
      if (job.postedBy == userId) {
        return const Left(ValidationFailure('Cannot apply to your own job'));
      }

      // Validate user hasn't already applied
      if (job.applicants.contains(userId)) {
        return const Left(
          ValidationFailure('You have already applied to this job'),
        );
      }

      // Validate job is open
      if (job.status != 'open') {
        return const Left(
          ValidationFailure('This job is no longer accepting applications'),
        );
      }

      // Apply to job
      await dataSource.applyToJob(jobId, userId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<JobEntity>>> getNearbyJobs(
    LocationEntity userLocation,
    double radiusKm,
  ) async {
    try {
      // 1. Get all open jobs from Firestore
      final jobs = await dataSource.fetchAllOpenJobs();

      // 2. Filter by distance using Haversine formula
      final nearbyJobs = jobs.where((job) {
        final distance = DistanceCalculator.haversine(
          userLocation.latitude,
          userLocation.longitude,
          job.location.latitude,
          job.location.longitude,
        );
        return distance <= radiusKm;
      }).toList();

      // 3. Sort by distance (nearest first)
      nearbyJobs.sort((a, b) {
        final distanceA = DistanceCalculator.haversine(
          userLocation.latitude,
          userLocation.longitude,
          a.location.latitude,
          a.location.longitude,
        );
        final distanceB = DistanceCalculator.haversine(
          userLocation.latitude,
          userLocation.longitude,
          b.location.latitude,
          b.location.longitude,
        );
        return distanceA.compareTo(distanceB);
      });

      return Right(nearbyJobs);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, JobEntity>> getJobById(String jobId) async {
    try {
      final job = await dataSource.fetchJobById(jobId);
      return Right(job);
    } on ServerException catch (e) {
      if (e.message.contains('not found')) {
        return Left(NotFoundFailure(e.message));
      }
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
