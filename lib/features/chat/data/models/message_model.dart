import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/message_entity.dart';

part 'message_model.g.dart';

/// Data model for MessageEntity with JSON serialization support.
///
/// This extends the domain entity and adds serialization capabilities
/// for Firestore and JSON operations. Uses snake_case for Firestore fields.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.senderId,
    required super.text,
    required super.timestamp,
    required super.attachments,
  });

  /// Creates a MessageModel from a MessageEntity
  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
      id: entity.id,
      senderId: entity.senderId,
      text: entity.text,
      timestamp: entity.timestamp,
      attachments: entity.attachments,
    );
  }

  /// Creates a MessageModel from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  /// Converts MessageModel to JSON
  Map<String, dynamic> toJson() => _$MessageModelToJson(this);

  /// Creates a MessageModel from Firestore document
  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return MessageModel(
      id: doc.id,
      senderId: data['sender_id'] as String,
      text: data['text'] as String,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      attachments: List<String>.from(data['attachments'] as List? ?? []),
    );
  }

  /// Converts MessageModel to Firestore document data
  Map<String, dynamic> toFirestore() {
    return {
      'sender_id': senderId,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'attachments': attachments,
    };
  }

  /// Creates a copy of this MessageModel with updated fields
  MessageModel copyWith({
    String? id,
    String? senderId,
    String? text,
    DateTime? timestamp,
    List<String>? attachments,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      attachments: attachments ?? this.attachments,
    );
  }
}
