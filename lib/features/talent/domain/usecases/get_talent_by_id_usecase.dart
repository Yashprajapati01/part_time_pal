import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/domain/repositories/talent_repository.dart';

/// Use case for retrieving details of a specific talent by ID.
@lazySingleton
class GetTalentByIdUseCase {
  final TalentRepository repository;

  GetTalentByIdUseCase(this.repository);

  /// Executes the use case to get talent details.
  ///
  /// Returns [Right(TalentEntity)] with talent details on success,
  /// or [Left(Failure)] if talent not found or other error occurs.
  Future<Either<Failure, TalentEntity>> call(String talentId) async {
    if (talentId.isEmpty) {
      return const Left(ValidationFailure('Talent ID cannot be empty'));
    }

    return await repository.getTalentById(talentId);
  }
}
