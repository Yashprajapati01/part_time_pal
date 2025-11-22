import 'package:equatable/equatable.dart';

/// Domain entity representing a chat conversation between two users.
///
/// Each chat is associated with either a job or a talent (never both),
/// ensuring context-aware conversations.
class ChatEntity extends Equatable {
  /// Unique identifier for the chat
  final String id;

  /// Array of exactly 2 user IDs participating in the chat
  final List<String> users;

  /// Reference to job document (null if talent context)
  final String? jobId;

  /// Reference to talent document (null if job context)
  final String? talentId;

  /// Text of most recent message (for preview)
  final String lastMessage;

  /// Timestamp of most recent message (for sorting)
  final DateTime lastTimestamp;

  /// Timestamp when chat was created
  final DateTime createdAt;

  const ChatEntity({
    required this.id,
    required this.users,
    this.jobId,
    this.talentId,
    required this.lastMessage,
    required this.lastTimestamp,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    users,
    jobId,
    talentId,
    lastMessage,
    lastTimestamp,
    createdAt,
  ];
}
