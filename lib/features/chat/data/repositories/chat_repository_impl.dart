import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/core/error/exceptions.dart';
import 'package:part_time_pal_2/core/error/failures.dart';
import 'package:part_time_pal_2/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:part_time_pal_2/features/chat/data/models/chat_model.dart';
import 'package:part_time_pal_2/features/chat/data/models/message_model.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/chat_entity.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/message_entity.dart';
import 'package:part_time_pal_2/features/chat/domain/repositories/chat_repository.dart';

/// Implementation of ChatRepository.
///
/// Coordinates data source operations and applies business logic including
/// XOR validation and chat uniqueness enforcement.
@LazySingleton(as: ChatRepository)
class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource dataSource;

  ChatRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, ChatEntity>> createOrGetChat({
    required String userId1,
    required String userId2,
    String? jobId,
    String? talentId,
  }) async {
    try {
      // Validate XOR constraint
      if ((jobId == null && talentId == null) ||
          (jobId != null && talentId != null)) {
        return const Left(
          ValidationFailure(
            'Chat must belong to either a job or talent, not both or neither',
          ),
        );
      }

      // Sort users array alphabetically for consistent querying
      final users = [userId1, userId2]..sort();

      // Check for existing chat
      final existingChat = await dataSource.findExistingChat(
        users: users,
        jobId: jobId,
        talentId: talentId,
      );

      if (existingChat != null) {
        return Right(existingChat);
      }

      // Create new chat
      final newChat = ChatModel(
        id: '',
        users: users,
        jobId: jobId,
        talentId: talentId,
        lastMessage: '',
        lastTimestamp: DateTime.now(),
        createdAt: DateTime.now(),
      );

      final createdChat = await dataSource.createChat(newChat);
      return Right(createdChat);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendMessage({
    required String chatId,
    required MessageEntity message,
  }) async {
    try {
      // Validate message text is non-empty
      if (message.text.trim().isEmpty) {
        return const Left(ValidationFailure('Message cannot be empty'));
      }

      // Convert MessageEntity to MessageModel
      final messageModel = MessageModel.fromEntity(message);

      // Send message
      await dataSource.sendMessage(chatId, messageModel);

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<MessageEntity>>> getMessages(String chatId) {
    try {
      return dataSource
          .fetchMessages(chatId)
          .map((messages) => Right<Failure, List<MessageEntity>>(messages));
    } on ServerException catch (e) {
      return Stream.value(Left(ServerFailure(e.message)));
    } catch (e) {
      return Stream.value(Left(ServerFailure(e.toString())));
    }
  }

  @override
  Future<Either<Failure, List<ChatEntity>>> getUserChats(String userId) async {
    try {
      final chats = await dataSource.fetchUserChats(userId);
      return Right(chats);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ChatEntity>> getChatById(String chatId) async {
    try {
      final chat = await dataSource.getChatById(chatId);
      return Right(chat);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
