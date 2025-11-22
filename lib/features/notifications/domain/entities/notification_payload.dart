import 'package:equatable/equatable.dart';

class NotificationPayload extends Equatable {
  final String type;
  final String? jobId;
  final String? talentId;
  final String? chatId;
  final String senderId;

  const NotificationPayload({
    required this.type,
    this.jobId,
    this.talentId,
    this.chatId,
    required this.senderId,
  });

  factory NotificationPayload.fromMap(Map<String, dynamic> map) {
    return NotificationPayload(
      type: map['type'] as String? ?? '',
      jobId: map['jobId'] as String?,
      talentId: map['talentId'] as String?,
      chatId: map['chatId'] as String?,
      senderId: map['senderId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      if (jobId != null) 'jobId': jobId,
      if (talentId != null) 'talentId': talentId,
      if (chatId != null) 'chatId': chatId,
      'senderId': senderId,
    };
  }

  @override
  List<Object?> get props => [type, jobId, talentId, chatId, senderId];
}
