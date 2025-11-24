import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:part_time_pal_2/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Use case for fetching complete dashboard data
@injectable
class GetDashboardDataUseCase {
  final DashboardRepository _repository;

  GetDashboardDataUseCase(this._repository);

  Future<Either<Failure, DashboardData>> call(String userId) {
    return _repository.getDashboardData(userId);
  }
}
