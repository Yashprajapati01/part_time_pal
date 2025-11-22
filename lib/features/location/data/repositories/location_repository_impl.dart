import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/location/data/datasources/location_remote_data_source.dart';
import 'package:part_time_pal_2/features/location/data/datasources/location_service.dart';
import 'package:part_time_pal_2/features/location/data/models/location_model.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/location/domain/repositories/location_repository.dart';

/// Implementation of LocationRepository that coordinates between
/// LocationService (GPS) and LocationRemoteDataSource (Firestore).
@LazySingleton(as: LocationRepository)
class LocationRepositoryImpl implements LocationRepository {
  final LocationService locationService;
  final LocationRemoteDataSource remoteDataSource;

  LocationRepositoryImpl(this.locationService, this.remoteDataSource);

  @override
  Future<Either<Failure, LocationEntity>> getCurrentLocation() async {
    try {
      final location = await locationService.getCurrentPosition();
      return Right(location);
    } on LocationPermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } on LocationServiceException catch (e) {
      return Left(ServiceFailure(e.message));
    } catch (e) {
      return Left(
        ServiceFailure('Failed to get current location: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> saveUserLocation(
    String userId,
    LocationEntity location,
  ) async {
    try {
      final locationModel = LocationModel.fromEntity(location);
      await remoteDataSource.saveLocation(userId, locationModel);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to save location: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, LocationEntity>> getUserLocation(String userId) async {
    try {
      final location = await remoteDataSource.getLocation(userId);
      return Right(location);
    } on ServerException catch (e) {
      if (e.message.contains('not found') || e.message.contains('not set')) {
        return Left(NotFoundFailure(e.message));
      }
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(
        ServerFailure('Failed to get user location: ${e.toString()}'),
      );
    }
  }
}
