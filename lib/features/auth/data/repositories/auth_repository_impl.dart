import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:part_time_pal_2/features/auth/domain/entities/user_entity.dart';
import 'package:part_time_pal_2/features/auth/domain/repositories/auth_repository.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, UserEntity>> signIn(
    String email,
    String password,
  ) async {
    try {
      final user = await remoteDataSource.signIn(email, password);
      return Right(user);
    } on ServerException catch (e) {
      return Left(_mapServerExceptionToFailure(e));
    } on SocketException {
      return const Left(NetworkFailure('No internet connection'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUp(
    String email,
    String password,
  ) async {
    try {
      final user = await remoteDataSource.signUp(email, password);
      return Right(user);
    } on ServerException catch (e) {
      return Left(_mapServerExceptionToFailure(e));
    } on SocketException {
      return const Left(NetworkFailure('No internet connection'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await remoteDataSource.signOut();
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Stream<Either<Failure, UserEntity?>> listenAuthState() {
    try {
      return remoteDataSource.listenAuthState().map((user) => Right(user));
    } catch (e) {
      return Stream.value(
        Left(ServerFailure('Failed to listen to auth state: $e')),
      );
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    try {
      await remoteDataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(_mapServerExceptionToFailure(e));
    } on SocketException {
      return const Left(NetworkFailure('No internet connection'));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  Failure _mapServerExceptionToFailure(ServerException exception) {
    final code = exception.code;

    if (code != null) {
      switch (code) {
        case 'user-not-found':
          return const AuthFailure('No user found with this email');
        case 'wrong-password':
          return const AuthFailure('Incorrect password');
        case 'email-already-in-use':
          return const AuthFailure('An account already exists with this email');
        case 'invalid-email':
          return const AuthFailure('Invalid email address');
        case 'weak-password':
          return const AuthFailure('Password is too weak');
        case 'user-disabled':
          return const AuthFailure('This account has been disabled');
        case 'too-many-requests':
          return const AuthFailure('Too many attempts. Please try again later');
        case 'operation-not-allowed':
          return const AuthFailure('This operation is not allowed');
        default:
          return AuthFailure(exception.message);
      }
    }

    return AuthFailure(exception.message);
  }
}
