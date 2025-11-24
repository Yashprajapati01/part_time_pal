import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/profile_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/repositories/profile_repository.dart';

@injectable
class ToggleRoleUseCase {
  final ProfileRepository repository;

  ToggleRoleUseCase(this.repository);

  Future<Either<Failure, ProfileEntity>> call(
    String userId,
    bool isProvider,
    bool isTalent,
  ) {
    return repository.toggleRole(userId, isProvider, isTalent);
  }
}

