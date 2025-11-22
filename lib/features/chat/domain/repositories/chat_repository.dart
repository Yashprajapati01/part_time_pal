import 'package:dartz/dartz.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/chat_entity.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/message_entity.dart';

/// Abstract repository interface for chat operations.
///
/// This defines the contract for chat-related operations that will be
/// implemented by the data layer. It uses the Either type for functional
/// error handling, returning either a Failure or the expected result.
abstract class ChatRepository {
  /// Creates a new chat or retrieves existing one for a job/talent context.
  ///
  /// Parameters:
  /// - [userId1]: First participant's Firebase Auth UID
  /// - [userId2]: Second participant's Firebase Auth UID
  /// - [jobId]: Reference to job document (null if talent context)
  /// - [talentId]: Reference to talent document (null if job context)
  ///
  /// Returns [Right(ChatEntity)] on success with the chat (new or existing),
  /// or [Left(Failure)] on error.
  ///
  /// Note: Exactly one of jobId or talentId must be non-null (XOR constraint).
  Future<Either<Failure, ChatEntity>> createOrGetChat({
    required String userId1,
    required String userId2,
    String? jobId,
    String? talentId,
  });

  /// Sends a message in a chat.
  ///
  /// Parameters:
  /// - [chatId]: The unique identifier of the chat
  /// - [message]: The message entity to send
  ///
  /// Returns [Right(void)] on success,
  /// or [Left(Failure)] on error.
  Future<Either<Failure, void>> sendMessage({
    required String chatId,
    required MessageEntity message,
  });

  /// Retrieves messages for a chat with real-time updates.
  ///
  /// Parameters:
  /// - [chatId]: The unique identifier of the chat
  ///
  /// Returns a Stream that emits [Right(List<MessageEntity>)] with messages
  /// ordered by timestamp, or [Left(Failure)] on error.
  Stream<Either<Failure, List<MessageEntity>>> getMessages(String chatId);

  /// Retrieves all chats for a user.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the user
  ///
  /// Returns [Right(List<ChatEntity>)] with user's chats sorted by
  /// lastTimestamp descending, or [Left(Failure)] on error.
  Future<Either<Failure, List<ChatEntity>>> getUserChats(String userId);

  /// Retrieves a chat by its ID.
  ///
  /// Parameters:
  /// - [chatId]: The unique identifier of the chat
  ///
  /// Returns [Right(ChatEntity)] with chat details,
  /// or [Left(Failure)] on error (not found, etc.).
  Future<Either<Failure, ChatEntity>> getChatById(String chatId);
}
