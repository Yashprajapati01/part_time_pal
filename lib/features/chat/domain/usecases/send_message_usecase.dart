import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/message_entity.dart';
import 'package:part_time_pal_2/features/chat/domain/repositories/chat_repository.dart';
import 'package:part_time_pal_2/features/notifications/domain/usecases/send_chat_notification_usecase.dart';

@lazySingleton
class SendMessageUseCase {
  final ChatRepository repository;
  final SendChatNotificationUseCase sendChatNotificationUseCase;

  SendMessageUseCase(this.repository, this.sendChatNotificationUseCase);

  Future<Either<Failure, void>> call({
    required String chatId,
    required MessageEntity message,
  }) async {
    if (message.text.trim().isEmpty) {
      return const Left(ValidationFailure('Message cannot be empty'));
    }

    if (message.text.length > 1000) {
      return const Left(
        ValidationFailure('Message cannot exceed 1000 characters'),
      );
    }

    if (chatId.isEmpty) {
      return const Left(ValidationFailure('Chat ID must be provided'));
    }

    // Send message
    final result = await repository.sendMessage(
      chatId: chatId,
      message: message,
    );

    return result.fold((failure) => Left(failure), (_) async {
      // Get chat to find recipient
      final chatResult = await repository.getChatById(chatId);

      // Send notification (don't fail the message send if notification fails)
      await chatResult.fold((failure) => Future.value(), (chat) async {
        try {
          // Find recipient (the user who is not the sender)
          final recipientId = chat.users.firstWhere(
            (userId) => userId != message.senderId,
            orElse: () => '',
          );

          if (recipientId.isNotEmpty) {
            await sendChatNotificationUseCase(
              targetUserId: recipientId,
              senderId: message.senderId,
              chatId: chatId,
              title: 'New Message',
              body: message.text,
            );
          }
        } catch (e) {
          // Log error but don't fail the operation
          print('Failed to send chat notification: $e');
        }
      });

      return const Right(null);
    });
  }
}
