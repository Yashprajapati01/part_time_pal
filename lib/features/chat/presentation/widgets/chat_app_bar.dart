import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/chat/domain/entities/chat_entity.dart';

/// Custom app bar for chat page.
///
/// Displays back button, other participant's name, and context badge
/// (job title or talent category).
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final ChatEntity chat;
  final String otherUserName;
  final String? contextLabel;

  const ChatAppBar({
    super.key,
    required this.chat,
    required this.otherUserName,
    this.contextLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            otherUserName,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          if (contextLabel != null) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(
                  chat.jobId != null ? Icons.work : Icons.person,
                  size: 12,
                  color: theme.colorScheme.onPrimary.withOpacity(0.8),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    contextLabel!,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onPrimary.withOpacity(0.8),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      backgroundColor: theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
