import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signIn(String email, String password);
  Future<Either<Failure, UserEntity>> signUp(String email, String password);
  Future<Either<Failure, void>> signOut();
  Stream<Either<Failure, UserEntity?>> listenAuthState();
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);
}
