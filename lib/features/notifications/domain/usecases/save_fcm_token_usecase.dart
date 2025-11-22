import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/notifications/domain/repositories/notification_repository.dart';

@lazySingleton
class SaveFcmTokenUseCase {
  final NotificationRepository repository;

  SaveFcmTokenUseCase(this.repository);

  Future<Either<Failure, void>> call(String userId) async {
    // Get FCM token
    final tokenResult = await repository.getFcmToken();

    return tokenResult.fold((failure) => Left(failure), (token) async {
      // Save token to Firestore
      return await repository.saveFcmToken(userId, token);
    });
  }
}
