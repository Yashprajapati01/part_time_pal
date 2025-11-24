import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Use case for toggling earnings visibility preference
@injectable
class ToggleEarningsVisibilityUseCase {
  final DashboardRepository _repository;

  ToggleEarningsVisibilityUseCase(this._repository);

  Future<Either<Failure, void>> call(String userId, bool hide) {
    return _repository.toggleEarningsVisibility(userId, hide);
  }
}
