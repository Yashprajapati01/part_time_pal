import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';

/// Abstract repository interface for job operations.
///
/// Defines the contract for job-related data operations following
/// the Repository pattern. Returns Either type for functional error handling.
abstract class JobRepository {
  /// Creates a new job posting.
  ///
  /// Returns the created [JobEntity] with generated ID on success,
  /// or a [Failure] on error.
  Future<Either<Failure, JobEntity>> addJob(JobEntity job);

  /// Updates an existing job posting.
  ///
  /// Returns the updated [JobEntity] on success,
  /// or a [Failure] on error.
  Future<Either<Failure, JobEntity>> updateJob(JobEntity job);

  /// Deletes a job posting.
  ///
  /// Validates that the [userId] matches the job owner before deletion.
  /// Returns void on success, or a [Failure] on error.
  Future<Either<Failure, void>> deleteJob(String jobId, String userId);

  /// Adds a user to the job's applicants list.
  ///
  /// Uses Firestore arrayUnion for concurrency-safe updates.
  /// Returns void on success, or a [Failure] on error.
  Future<Either<Failure, void>> applyToJob(String jobId, String userId);

  /// Fetches jobs within a specified radius of the user's location.
  ///
  /// Filters jobs by distance using Haversine formula and sorts by proximity.
  /// Only returns jobs with status "open".
  ///
  /// [userLocation] - The user's current location
  /// [radiusKm] - Search radius in kilometers (default 10km)
  ///
  /// Returns a list of [JobEntity] sorted by distance,
  /// or a [Failure] on error.
  Future<Either<Failure, List<JobEntity>>> getNearbyJobs(
    LocationEntity userLocation,
    double radiusKm,
  );

  /// Fetches a single job by its ID.
  ///
  /// Returns the [JobEntity] on success,
  /// or a [Failure] on error (e.g., job not found).
  Future<Either<Failure, JobEntity>> getJobById(String jobId);
}
