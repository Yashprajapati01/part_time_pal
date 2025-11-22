import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/hirer_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/repositories/activity_repository.dart';

/// Use case for fetching users who want to hire the current user's talents.
///
/// This use case retrieves all talents owned by the user where other users
/// have expressed interest in hiring, allowing service providers to respond
/// to potential clients.
@lazySingleton
class GetHirersUseCase {
  final ActivityRepository repository;

  GetHirersUseCase(this.repository);

  /// Executes the use case to fetch hirers.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the current user
  ///
  /// Returns [Right(List<HirerActivity>)] on success or
  /// [Left(Failure)] on error.
  Future<Either<Failure, List<HirerActivity>>> call(String userId) {
    return repository.getHirers(userId);
  }
}
