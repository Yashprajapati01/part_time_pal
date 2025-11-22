import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/core/utils/distance_calculator.dart';
import 'package:part_time_pal_2/features/location/domain/entities/location_entity.dart';
import 'package:part_time_pal_2/features/talent/data/datasources/talent_remote_data_source.dart';
import 'package:part_time_pal_2/features/talent/data/models/talent_model.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart';

/// Implementation of TalentRepository that coordinates Firestore operations
/// and applies business logic like distance filtering.
@LazySingleton(as: TalentRepository)
class TalentRepositoryImpl implements TalentRepository {
  final TalentRemoteDataSource remoteDataSource;

  TalentRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, TalentEntity>> addTalent(TalentEntity talent) async {
    try {
      final talentModel = TalentModel.fromEntity(talent);
      final result = await remoteDataSource.addTalent(talentModel);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to add talent: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, TalentEntity>> updateTalent(
    TalentEntity talent,
  ) async {
    try {
      final talentModel = TalentModel.fromEntity(talent);
      final result = await remoteDataSource.updateTalent(talentModel);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to update talent: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<TalentEntity>>> getNearbyTalents(
    LocationEntity userLocation,
    double radiusKm,
  ) async {
    try {
      // 1. Fetch all active talents from Firestore
      final talents = await remoteDataSource.getAllActiveTalents();

      // 2. Filter by distance using Haversine formula
      final nearbyTalents = talents.where((talent) {
        final distance = DistanceCalculator.haversine(
          userLocation.latitude,
          userLocation.longitude,
          talent.location.latitude,
          talent.location.longitude,
        );
        return distance <= radiusKm;
      }).toList();

      // 3. Sort by distance (nearest first)
      nearbyTalents.sort((a, b) {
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

      return Right(nearbyTalents);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(
        ServerFailure('Failed to get nearby talents: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, List<TalentEntity>>> getUserTalents(
    String userId,
  ) async {
    try {
      final talents = await remoteDataSource.getUserTalents(userId);
      return Right(talents);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to get user talents: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> toggleTalentStatus(
    String talentId,
    String status,
  ) async {
    try {
      await remoteDataSource.updateTalentStatus(talentId, status);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(
        ServerFailure('Failed to toggle talent status: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, TalentEntity>> getTalentById(String talentId) async {
    try {
      final talent = await remoteDataSource.getTalentById(talentId);
      return Right(talent);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to get talent: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTalent(
    String talentId,
    String userId,
  ) async {
    try {
      await remoteDataSource.deleteTalent(talentId, userId);
      return const Right(null);
    } on ServerException catch (e) {
      if (e.code == 'unauthorized') {
        return Left(AuthorizationFailure(e.message));
      }
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to delete talent: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> hireTalent(
    String talentId,
    String userId,
  ) async {
    try {
      await remoteDataSource.hireTalent(talentId, userId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to hire talent: ${e.toString()}'));
    }
  }
}
