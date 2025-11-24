import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:part_time_pal_2/features/profile/data/models/profile_model.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/profile_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/repositories/profile_repository.dart';

@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, ProfileEntity>> getProfile(String userId) async {
    try {
      final profile = await remoteDataSource.getProfile(userId);
      return Right(profile);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to get profile: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ProfileEntity>> updateProfile(
    String userId,
    ProfileEntity profile,
  ) async {
    try {
      final updatedProfile = await remoteDataSource.updateProfile(
        userId,
        profile as ProfileModel,
      );
      return Right(updatedProfile);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to update profile: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> uploadPortfolioImage(
    String userId,
    String filePath,
  ) async {
    try {
      final url = await remoteDataSource.uploadPortfolioImage(userId, filePath);
      return Right(url);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to upload image: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deletePortfolioImage(
    String userId,
    String imageUrl,
  ) async {
    try {
      await remoteDataSource.deletePortfolioImage(userId, imageUrl);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to delete image: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ProfileEntity>> toggleRole(
    String userId,
    bool isProvider,
    bool isTalent,
  ) async {
    try {
      final profile = await remoteDataSource.toggleRole(
        userId,
        isProvider,
        isTalent,
      );
      return Right(profile);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to toggle role: ${e.toString()}'));
    }
  }
}

