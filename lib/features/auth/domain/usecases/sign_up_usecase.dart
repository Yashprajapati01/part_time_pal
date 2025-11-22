import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/auth/domain/entities/user_entity.dart';
import 'package:part_time_pal_2/features/auth/domain/repositories/auth_repository.dart';

@lazySingleton
class SignUpUseCase {
  final AuthRepository repository;

  SignUpUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call(
    String email,
    String password,
  ) async {
    // Email validation
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return const Left(ValidationFailure('Invalid email format'));
    }

    // Password validation
    if (password.length < 6) {
      return const Left(
        ValidationFailure('Password must be at least 6 characters'),
      );
    }

    return await repository.signUp(email, password);
  }
}
