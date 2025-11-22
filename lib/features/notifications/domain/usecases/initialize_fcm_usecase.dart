import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/notifications/domain/repositories/notification_repository.dart';

@lazySingleton
class InitializeFcmUseCase {
  final NotificationRepository repository;

  InitializeFcmUseCase(this.repository);

  Future<Either<Failure, void>> call() async {
    return await repository.initializeFcm();
  }
}
