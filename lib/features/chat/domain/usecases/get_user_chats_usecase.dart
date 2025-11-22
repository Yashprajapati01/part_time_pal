import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/chat_entity.dart';
import 'package:part_time_pal_2/features/chat/domain/repositories/chat_repository.dart';

/// Use case for retrieving all chats for a user.
///
/// Fetches all chats where the user is a participant, sorted by
/// lastTimestamp descending (most recent first).
@lazySingleton
class GetUserChatsUseCase {
  final ChatRepository repository;

  GetUserChatsUseCase(this.repository);

  /// Executes the use case.
  ///
  /// Parameters:
  /// - [userId]: The Firebase Auth UID of the user
  ///
  /// Returns [Right(List<ChatEntity>)] with user's chats sorted by
  /// lastTimestamp descending, or [Left(Failure)] on error.
  Future<Either<Failure, List<ChatEntity>>> call(String userId) async {
    // Validate userId is provided
    if (userId.isEmpty) {
      return const Left(ValidationFailure('User ID must be provided'));
    }

    // Call repository to get user chats
    return await repository.getUserChats(userId);
  }
}
