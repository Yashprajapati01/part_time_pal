import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/profile/domain/entities/profile_entity.dart';
import 'package:part_time_pal_2/features/profile/domain/repositories/profile_repository.dart';

@injectable
class UpdateProfileUseCase {
  final ProfileRepository repository;

  UpdateProfileUseCase(this.repository);

  Future<Either<Failure, ProfileEntity>> call(
    String userId,
    ProfileEntity profile,
  ) {
    return repository.updateProfile(userId, profile);
  }
}

