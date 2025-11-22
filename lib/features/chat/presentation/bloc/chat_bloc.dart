import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/features/chat/domain/usecases/create_or_get_chat_usecase.dart';
import 'package:part_time_pal_2/features/chat/domain/usecases/get_messages_usecase.dart';
import 'package:part_time_pal_2/features/chat/domain/usecases/get_user_chats_usecase.dart';
import 'package:part_time_pal_2/features/chat/domain/usecases/send_message_usecase.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_event.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_state.dart';

/// BLoC for managing chat-related state and business logic.
///
/// Handles all chat operations including creation, message sending,
/// message fetching, and chat list retrieval.
@injectable
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final CreateOrGetChatUseCase createOrGetChatUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final GetMessagesUseCase getMessagesUseCase;
  final GetUserChatsUseCase getUserChatsUseCase;

  StreamSubscription? _messagesSubscription;

  ChatBloc({
    required this.createOrGetChatUseCase,
    required this.sendMessageUseCase,
    required this.getMessagesUseCase,
    required this.getUserChatsUseCase,
  }) : super(const ChatInitial()) {
    on<CreateOrGetChatRequested>(_onCreateOrGetChatRequested);
    on<SendMessageRequested>(_onSendMessageRequested);
    on<LoadMessagesRequested>(_onLoadMessagesRequested);
    on<LoadUserChatsRequested>(_onLoadUserChatsRequested);
  }

  Future<void> _onCreateOrGetChatRequested(
    CreateOrGetChatRequested event,
    Emitter<ChatState> emit,
  ) async {
    emit(const ChatLoading());

    final result = await createOrGetChatUseCase(
      userId1: event.userId1,
      userId2: event.userId2,
      jobId: event.jobId,
      talentId: event.talentId,
    );

    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (chat) => emit(ChatCreated(chat)),
    );
  }

  Future<void> _onSendMessageRequested(
    SendMessageRequested event,
    Emitter<ChatState> emit,
  ) async {
    // Don't emit ChatLoading to avoid clearing the messages UI
    // The stream will update automatically when the message is saved

    final result = await sendMessageUseCase(
      chatId: event.chatId,
      message: event.message,
    );

    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (_) {
        // Emit MessageSent, but don't clear the current state
        // The stream subscription will emit MessagesLoaded with updated messages
        emit(const MessageSent());
      },
    );
  }

  Future<void> _onLoadMessagesRequested(
    LoadMessagesRequested event,
    Emitter<ChatState> emit,
  ) async {
    // Cancel previous subscription if exists
    await _messagesSubscription?.cancel();

    emit(const ChatLoading());

    // Subscribe to messages stream using emit.forEach
    await emit.forEach<dynamic>(
      getMessagesUseCase(event.chatId),
      onData: (result) {
        return result.fold(
          (failure) => ChatError(failure.message),
          (messages) => MessagesLoaded(messages),
        );
      },
      onError: (error, stackTrace) => ChatError(error.toString()),
    );
  }

  Future<void> _onLoadUserChatsRequested(
    LoadUserChatsRequested event,
    Emitter<ChatState> emit,
  ) async {
    emit(const ChatLoading());

    final result = await getUserChatsUseCase(event.userId);

    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (chats) => emit(UserChatsLoaded(chats)),
    );
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    return super.close();
  }
}
