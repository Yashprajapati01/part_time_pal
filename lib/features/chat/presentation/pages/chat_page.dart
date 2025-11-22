import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/message_entity.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_event.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_state.dart';
import 'package:part_time_pal_2/features/chat/presentation/widgets/chat_input_field.dart';
import 'package:part_time_pal_2/features/chat/presentation/widgets/message_bubble.dart';

/// Page for displaying and managing a chat conversation.
///
/// Shows messages in real-time and allows sending new messages.
class ChatPage extends StatefulWidget {
  final String chatId;

  const ChatPage({super.key, required this.chatId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ScrollController _scrollController = ScrollController();
  String? _otherUserName;
  String? _contextLabel;
  bool? _isJobChat;
  List<MessageEntity>? _lastMessages; // Store last loaded messages

  @override
  void initState() {
    super.initState();
    // Load messages for this chat
    context.read<ChatBloc>().add(LoadMessagesRequested(widget.chatId));
    // Load chat details (user name, context label)
    _loadChatDetails();
  }

  Future<void> _loadChatDetails() async {
    try {
      final chatDoc = await FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .get();

      if (chatDoc.exists && mounted) {
        final data = chatDoc.data()!;
        final users = List<String>.from(data['users'] ?? []);
        final authState = context.read<AuthBloc>().state;
        
        if (authState is Authenticated) {
          final currentUserId = authState.user.id;
          final otherUserId = users.firstWhere(
            (id) => id != currentUserId,
            orElse: () => '',
          );

          if (otherUserId.isNotEmpty) {
            // Fetch other user's name
            final userDoc = await FirebaseFirestore.instance
                .collection('users')
                .doc(otherUserId)
                .get();

            if (userDoc.exists && mounted) {
              final userData = userDoc.data();
              final name = userData?['name'] as String?;
              final email = userData?['email'] as String?;
              final displayName = name ?? (email?.split('@')[0] ?? 'Unknown User');
              
              setState(() {
                _otherUserName = displayName;
              });
            }
          }

          // Fetch context label (job title or talent category)
          String? contextLabel;
          bool? isJobChat;
          if (data['job_id'] != null) {
            isJobChat = true;
            try {
              final jobDoc = await FirebaseFirestore.instance
                  .collection('jobs')
                  .doc(data['job_id'] as String)
                  .get();
              if (jobDoc.exists) {
                contextLabel = jobDoc.data()?['title'] as String?;
              }
            } catch (e) {
              debugPrint('Error fetching job title: $e');
            }
          } else if (data['talent_id'] != null) {
            isJobChat = false;
            try {
              final talentDoc = await FirebaseFirestore.instance
                  .collection('talents')
                  .doc(data['talent_id'] as String)
                  .get();
              if (talentDoc.exists) {
                final category = talentDoc.data()?['category'] as String?;
                final subCategory = talentDoc.data()?['sub_category'] as String?;
                contextLabel = subCategory ?? category;
              }
            } catch (e) {
              debugPrint('Error fetching talent category: $e');
            }
          }

          if (mounted) {
            setState(() {
              _contextLabel = contextLabel;
              _isJobChat = isJobChat;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading chat details: $e');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _buildMessagesList(
    List<MessageEntity> messages,
    String? currentUserId,
    ColorScheme colorScheme,
  ) {
    return Column(
      children: [
        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 64,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No messages yet',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: GoogleFonts.poppins().fontFamily,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Start the conversation!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontFamily: GoogleFonts.poppins().fontFamily,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isCurrentUser =
                        message.senderId == currentUserId;

                    return MessageBubble(
                      message: message,
                      isCurrentUser: isCurrentUser,
                    );
                  },
                ),
        ),
        ChatInputField(
          chatId: widget.chatId,
          onSend: _handleSendMessage,
        ),
      ],
    );
  }

  void _handleSendMessage(String text) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! Authenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to send messages')),
      );
      return;
    }

    final message = MessageEntity(
      id: '',
      senderId: authState.user.id,
      text: text,
      timestamp: DateTime.now(),
      attachments: const [],
    );

    context.read<ChatBloc>().add(
      SendMessageRequested(chatId: widget.chatId, message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final currentUserId = authState is Authenticated ? authState.user.id : null;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _otherUserName ?? 'Chat',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: GoogleFonts.poppins().fontFamily,
              ),
            ),
            if (_contextLabel != null) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    _isJobChat == true ? Icons.work : Icons.person,
                    size: 12,
                    color: colorScheme.onPrimary.withOpacity(0.8),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      _contextLabel!,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onPrimary.withOpacity(0.8),
                        fontFamily: GoogleFonts.poppins().fontFamily,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
      ),
      body: BlocConsumer<ChatBloc, ChatState>(
        listener: (context, state) {
          if (state is ChatError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is MessageSent) {
            // Message sent successfully, scroll to bottom
            Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
          } else if (state is MessagesLoaded) {
            // Store the messages for when MessageSent is emitted
            _lastMessages = state.messages;
            // New messages loaded, scroll to bottom
            Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
          }
        },
        builder: (context, state) {
          // Handle MessageSent state - keep showing previous messages
          if (state is MessageSent && _lastMessages != null) {
            // Continue showing previous messages while waiting for stream update
            return _buildMessagesList(_lastMessages!, currentUserId, colorScheme);
          }

          if (state is ChatLoading && state is! MessagesLoaded) {
            // If we have previous messages, show them instead of loading
            if (_lastMessages != null) {
              return _buildMessagesList(_lastMessages!, currentUserId, colorScheme);
            }
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MessagesLoaded) {
            final messages = state.messages;
            _lastMessages = messages; // Store for future use

            return _buildMessagesList(messages, currentUserId, colorScheme);
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  'Unable to load messages',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 16,
                    fontFamily: GoogleFonts.poppins().fontFamily,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
