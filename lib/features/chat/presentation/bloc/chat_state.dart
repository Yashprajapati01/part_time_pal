import 'package:equatable/equatable.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/chat_entity.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/message_entity.dart';

/// Base class for all chat states.
sealed class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any chat operations.
class ChatInitial extends ChatState {
  const ChatInitial();
}

/// State indicating a chat operation is in progress.
class ChatLoading extends ChatState {
  const ChatLoading();
}

/// State indicating a chat was successfully created or retrieved.
class ChatCreated extends ChatState {
  final ChatEntity chat;

  const ChatCreated(this.chat);

  @override
  List<Object?> get props => [chat];
}

/// State indicating a message was successfully sent.
class MessageSent extends ChatState {
  const MessageSent();
}

/// State containing loaded messages for a chat.
class MessagesLoaded extends ChatState {
  final List<MessageEntity> messages;

  const MessagesLoaded(this.messages);

  @override
  List<Object?> get props => [messages];
}

/// State containing loaded chats for a user.
class UserChatsLoaded extends ChatState {
  final List<ChatEntity> chats;

  const UserChatsLoaded(this.chats);

  @override
  List<Object?> get props => [chats];
}

/// State indicating an error occurred during a chat operation.
class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}
