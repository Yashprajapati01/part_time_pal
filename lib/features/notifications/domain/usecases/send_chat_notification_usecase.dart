import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/notifications/domain/repositories/notification_repository.dart';

@lazySingleton
class SendChatNotificationUseCase {
  final NotificationRepository repository;

  SendChatNotificationUseCase(this.repository);

  Future<Either<Failure, void>> call({
    required String targetUserId,
    required String senderId,
    required String chatId,
    required String title,
    required String body,
  }) async {
    return await repository.sendChatNotification(
      targetUserId: targetUserId,
      senderId: senderId,
      chatId: chatId,
      title: title,
      body: body,
    );
  }
}
