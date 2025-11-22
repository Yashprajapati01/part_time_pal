import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/location/domain/repositories/location_repository.dart';

/// Use case for retrieving the device's current GPS location.
///
/// This encapsulates the business logic for getting the current location,
/// including any validation or permission handling.
@lazySingleton
class GetCurrentLocationUseCase {
  final LocationRepository repository;

  GetCurrentLocationUseCase(this.repository);

  /// Executes the use case to get current location.
  ///
  /// Returns [Right(LocationEntity)] with current coordinates on success,
  /// or [Left(Failure)] on error (permission denied, GPS disabled, timeout, etc.).
  Future<Either<Failure, LocationEntity>> call() async {
    return await repository.getCurrentLocation();
  }
}
