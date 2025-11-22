import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/message_entity.dart';

/// Base class for all chat events.
sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

/// Event to create or retrieve a chat.
class CreateOrGetChatRequested extends ChatEvent {
  final String userId1;
  final String userId2;
  final String? jobId;
  final String? talentId;

  const CreateOrGetChatRequested({
    required this.userId1,
    required this.userId2,
    this.jobId,
    this.talentId,
  });

  @override
  List<Object?> get props => [userId1, userId2, jobId, talentId];
}

/// Event to send a message in a chat.
class SendMessageRequested extends ChatEvent {
  final String chatId;
  final MessageEntity message;

  const SendMessageRequested({required this.chatId, required this.message});

  @override
  List<Object?> get props => [chatId, message];
}

/// Event to load messages for a chat with real-time updates.
class LoadMessagesRequested extends ChatEvent {
  final String chatId;

  const LoadMessagesRequested(this.chatId);

  @override
  List<Object?> get props => [chatId];
}

/// Event to load all chats for a user.
class LoadUserChatsRequested extends ChatEvent {
  final String userId;

  const LoadUserChatsRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}
