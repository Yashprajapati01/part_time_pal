import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/chat_entity.dart';

part 'chat_model.g.dart';

/// Data model for ChatEntity with JSON serialization support.
///
/// This extends the domain entity and adds serialization capabilities
/// for Firestore and JSON operations. Uses snake_case for Firestore fields.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChatModel extends ChatEntity {
  const ChatModel({
    required super.id,
    required super.users,
    super.jobId,
    super.talentId,
    required super.lastMessage,
    required super.lastTimestamp,
    required super.createdAt,
  });

  /// Creates a ChatModel from a ChatEntity
  factory ChatModel.fromEntity(ChatEntity entity) {
    return ChatModel(
      id: entity.id,
      users: entity.users,
      jobId: entity.jobId,
      talentId: entity.talentId,
      lastMessage: entity.lastMessage,
      lastTimestamp: entity.lastTimestamp,
      createdAt: entity.createdAt,
    );
  }

  /// Creates a ChatModel from JSON
  factory ChatModel.fromJson(Map<String, dynamic> json) =>
      _$ChatModelFromJson(json);

  /// Converts ChatModel to JSON
  Map<String, dynamic> toJson() => _$ChatModelToJson(this);

  /// Creates a ChatModel from Firestore document
  factory ChatModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ChatModel(
      id: doc.id,
      users: List<String>.from(data['users'] as List),
      jobId: data['job_id'] as String?,
      talentId: data['talent_id'] as String?,
      lastMessage: data['last_message'] as String? ?? '',
      lastTimestamp: (data['last_timestamp'] as Timestamp).toDate(),
      createdAt: (data['created_at'] as Timestamp).toDate(),
    );
  }

  /// Converts ChatModel to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'users': users,
      'job_id': jobId,
      'talent_id': talentId,
      'last_message': lastMessage,
      'last_timestamp': Timestamp.fromDate(lastTimestamp),
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  /// Creates a copy of this ChatModel with updated fields
  ChatModel copyWith({
    String? id,
    List<String>? users,
    String? jobId,
    String? talentId,
    String? lastMessage,
    DateTime? lastTimestamp,
    DateTime? createdAt,
  }) {
    return ChatModel(
      id: id ?? this.id,
      users: users ?? this.users,
      jobId: jobId ?? this.jobId,
      talentId: talentId ?? this.talentId,
      lastMessage: lastMessage ?? this.lastMessage,
      lastTimestamp: lastTimestamp ?? this.lastTimestamp,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
