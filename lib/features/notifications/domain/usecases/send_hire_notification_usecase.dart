import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/notifications/domain/repositories/notification_repository.dart';

@lazySingleton
class SendHireNotificationUseCase {
  final NotificationRepository repository;

  SendHireNotificationUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required String targetUserId,
    required String senderId,
    required String talentId,
    required String title,
    required String body,
  }) async {
    return await repository.sendHireNotification(
      targetUserId: targetUserId,
      senderId: senderId,
      talentId: talentId,
      title: title,
      body: body,
    );
  }
}
