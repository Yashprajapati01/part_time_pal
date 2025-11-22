import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:part_time_pal_2/config/api_config.dart';

@lazySingleton
class NotificationApiService {
  final http.Client client;

  NotificationApiService(this.client);

  // Use centralized API configuration
  String get _baseUrl => ApiConfig.baseUrl;

  Future<void> sendApplyNotification({
    required String targetUserId,
    required String senderId,
    required String jobId,
    required String title,
    required String body,
  }) async {
    try {
      print(
        '📡 [NotificationAPI] Sending apply notification to $_baseUrl/notify/apply',
      );
      print('📡 [NotificationAPI] Target: $targetUserId, Sender: $senderId');

      final response = await client.post(
        Uri.parse('$_baseUrl/notify/apply'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'targetUserId': targetUserId,
          'senderId': senderId,
          'jobId': jobId,
          'title': title,
          'body': body,
        }),
      );

      print('📡 [NotificationAPI] Response status: ${response.statusCode}');
      print('📡 [NotificationAPI] Response body: ${response.body}');

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body);
        throw Exception(
          error['error']?['message'] ?? 'Failed to send apply notification',
        );
      }
    } catch (e) {
      print('❌ [NotificationAPI] Error: $e');
      throw Exception('Failed to send apply notification: $e');
    }
  }

  Future<void> sendHireNotification({
    required String targetUserId,
    required String senderId,
    required String talentId,
    required String title,
    required String body,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/notify/hire'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'targetUserId': targetUserId,
          'senderId': senderId,
          'talentId': talentId,
          'title': title,
          'body': body,
        }),
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body);
        throw Exception(
          error['error']?['message'] ?? 'Failed to send hire notification',
        );
      }
    } catch (e) {
      throw Exception('Failed to send hire notification: $e');
    }
  }

  Future<void> sendChatNotification({
    required String targetUserId,
    required String senderId,
    required String chatId,
    required String title,
    required String body,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/notify/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'targetUserId': targetUserId,
          'senderId': senderId,
          'chatId': chatId,
          'title': title,
          'body': body,
        }),
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body);
        throw Exception(
          error['error']?['message'] ?? 'Failed to send chat notification',
        );
      }
    } catch (e) {
      throw Exception('Failed to send chat notification: $e');
    }
  }
}
