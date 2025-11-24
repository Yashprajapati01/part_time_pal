import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Use case for saving or unsaving a job
@injectable
class SaveJobUseCase {
  final DashboardRepository _repository;

  SaveJobUseCase(this._repository);

  Future<Either<Failure, void>> call(String userId, String jobId) {
    return _repository.toggleSaveJob(userId, jobId);
  }
}
