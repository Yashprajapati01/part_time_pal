import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotificationRouter {
  /// Handle notification tap and navigate to appropriate screen
  static void handleNotificationTap(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final type = data['type'] as String?;

    if (type == null || type.isEmpty) {
      // Invalid notification, go to home
      context.go('/');
      return;
    }

    switch (type) {
      case 'apply':
        // Navigate to Activity Center - Applicants tab
        context.go('/activity-center?tab=applicants');
        break;

      case 'hire':
        // Navigate to Activity Center - Hirers tab
        context.go('/activity-center?tab=hirers');
        break;

      case 'chat':
        // Navigate to specific chat
        final chatId = data['chatId'] as String?;
        if (chatId != null && chatId.isNotEmpty) {
          context.go('/chat/$chatId');
        } else {
          // Invalid chat ID, go to home
          context.go('/');
        }
        break;

      default:
        // Unknown notification type, go to home
        context.go('/');
    }
  }
}
