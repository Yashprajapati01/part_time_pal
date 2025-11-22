import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:part_time_pal_2/features/jobs/domain/repositories/job_repository.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';

/// Use case for fetching jobs within a specified radius.
///
/// Retrieves jobs near the user's location using Haversine distance
/// calculation and returns them sorted by proximity.
@lazySingleton
class GetNearbyJobsUseCase {
  final JobRepository repository;

  GetNearbyJobsUseCase(this.repository);

  /// Executes the use case to get nearby jobs.
  ///
  /// [userLocation] - The user's current location
  /// [radiusKm] - Search radius in kilometers (default 10km)
  ///
  /// Returns a list of [JobEntity] sorted by distance (nearest first),
  /// filtered to only include jobs with status "open".
  Future<Either<Failure, List<JobEntity>>> call(
    LocationEntity userLocation, {
    double radiusKm = 10.0,
  }) async {
    return repository.getNearbyJobs(userLocation, radiusKm);
  }
}
