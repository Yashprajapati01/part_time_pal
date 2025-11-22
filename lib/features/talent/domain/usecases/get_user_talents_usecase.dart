import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart';

/// Use case for retrieving all talents created by a specific user.
///
/// This encapsulates the business logic for fetching a user's talent profiles,
/// used for profile management and editing.
@lazySingleton
class GetUserTalentsUseCase {
  final TalentRepository repository;

  GetUserTalentsUseCase(this.repository);

  /// Executes the use case to get user's talents.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the user
  ///
  /// Returns [Right(List<TalentEntity>)] with user's talents (active and inactive),
  /// or [Left(Failure)] on error.
  Future<Either<Failure, List<TalentEntity>>> call(String userId) async {
    return await repository.getUserTalents(userId);
  }
}
