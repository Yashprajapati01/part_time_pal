import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart';

/// Use case for discovering talents within a specified radius.
///
/// This encapsulates the business logic for proximity-based talent search,
/// using the Haversine formula to filter by distance.
@lazySingleton
class GetNearbyTalentsUseCase {
  final TalentRepository repository;

  GetNearbyTalentsUseCase(this.repository);

  /// Executes the use case to get nearby talents.
  ///
  /// Parameters:
  /// - [userLocation]: The center point for the search
  /// - [radiusKm]: The search radius in kilometers (default 10.0)
  ///
  /// Returns [Right(List<TalentEntity>)] with talents sorted by distance,
  /// or [Left(Failure)] on error.
  Future<Either<Failure, List<TalentEntity>>> call(
    LocationEntity userLocation, {
    double radiusKm = 10.0,
  }) async {
    return await repository.getNearbyTalents(userLocation, radiusKm);
  }
}
