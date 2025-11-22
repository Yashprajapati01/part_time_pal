import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/my_hire_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/repositories/activity_repository.dart';

/// Use case for fetching talents that the current user has hired.
///
/// This use case retrieves all talent profiles where the user is listed
/// in the hirers array, allowing users to manage their hired service
/// providers and maintain communication.
@lazySingleton
class GetMyHiresUseCase {
  final ActivityRepository repository;

  GetMyHiresUseCase(this.repository);

  /// Executes the use case to fetch hired talents.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the current user
  ///
  /// Returns [Right(List<MyHireActivity>)] on success or
  /// [Left(Failure)] on error.
  Future<Either<Failure, List<MyHireActivity>>> call(String userId) {
    return repository.getMyHires(userId);
  }
}
