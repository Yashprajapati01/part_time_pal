import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/notifications/domain/repositories/notification_repository.dart';

@lazySingleton
class SendApplyNotificationUseCase {
  final NotificationRepository repository;

  SendApplyNotificationUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required String targetUserId,
    required String senderId,
    required String jobId,
    required String title,
    required String body,
  }) async {
    return await repository.sendApplyNotification(
      targetUserId: targetUserId,
      senderId: senderId,
      jobId: jobId,
      title: title,
      body: body,
    );
  }
}
