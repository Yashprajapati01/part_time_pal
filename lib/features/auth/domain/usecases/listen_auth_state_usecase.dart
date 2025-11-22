import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/auth/domain/entities/user_entity.dart';
import 'package:part_time_pal_2/features/auth/domain/repositories/auth_repository.dart';

@lazySingleton
class ListenAuthStateUseCase {
  final AuthRepository repository;

  ListenAuthStateUseCase(this.repository);

  Stream<Either<Failure, UserEntity?>> call() {
    return repository.listenAuthState();
  }
}
