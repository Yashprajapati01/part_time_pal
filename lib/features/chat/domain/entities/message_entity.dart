import 'package:equatable/equatable.dart';

/// Domain entity representing a single message within a chat.
class MessageEntity extends Equatable {
  /// Unique identifier for the message
  final String id;

  /// Firebase Auth UID of message sender
  final String senderId;

  /// Message content (max 1000 characters)
  final String text;

  /// When message was sent
  final DateTime timestamp;

  /// Array of attachment URLs (empty in initial version)
  final List<String> attachments;

  const MessageEntity({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.attachments,
  });

  @override
  List<Object?> get props => [id, senderId, text, timestamp, attachments];
}
