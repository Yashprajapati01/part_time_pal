import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/message_entity.dart';
import 'package:part_time_pal_2/features/chat/domain/repositories/chat_repository.dart';

/// Use case for retrieving messages for a chat with real-time updates.
///
/// Establishes a real-time Firestore listener that emits updates whenever
/// messages change.
@lazySingleton
class GetMessagesUseCase {
  final ChatRepository repository;

  GetMessagesUseCase(this.repository);

  /// Executes the use case.
  ///
  /// Parameters:
  /// - [chatId]: The unique identifier of the chat
  ///
  /// Returns a Stream that emits [Right(List<MessageEntity>)] with messages
  /// ordered by timestamp, or [Left(Failure)] on error.
  Stream<Either<Failure, List<MessageEntity>>> call(String chatId) {
    // Validate chatId is provided
    if (chatId.isEmpty) {
      return Stream.value(
        const Left(ValidationFailure('Chat ID must be provided')),
      );
    }

    // Call repository to get messages stream
    return repository.getMessages(chatId);
  }
}
