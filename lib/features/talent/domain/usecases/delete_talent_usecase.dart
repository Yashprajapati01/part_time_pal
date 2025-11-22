import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart';

/// Use case for deleting a talent profile.
@lazySingleton
class DeleteTalentUseCase {
  final TalentRepository repository;

  DeleteTalentUseCase(this.repository);

  /// Executes the use case to delete a talent.
  ///
  /// Validates that both talentId and userId are provided.
  ///
  /// Returns [Right(void)] on success,
  /// or [Left(ValidationFailure)] if validation fails,
  /// or [Left(AuthorizationFailure)] if user is not authorized,
  /// or [Left(ServerFailure)] if deletion fails.
  Future<Either<Failure, void>> call(String talentId, String userId) async {
    if (talentId.isEmpty) {
      return const Left(ValidationFailure('Talent ID cannot be empty'));
    }

    if (userId.isEmpty) {
      return const Left(ValidationFailure('User ID cannot be empty'));
    }

    return await repository.deleteTalent(talentId, userId);
  }
}
