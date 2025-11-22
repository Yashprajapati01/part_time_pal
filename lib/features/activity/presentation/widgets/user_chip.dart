import 'package:flutter/material.dart';

/// A widget that displays user information in a compact chip format.
///
/// Shows the user's avatar (if available) and display name in a Material Chip.
class UserChip extends StatelessWidget {
  final String userId;
  final String displayName;
  final String? avatarUrl;

  const UserChip({
    super.key,
    required this.userId,
    required this.displayName,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: avatarUrl != null
            ? ClipOval(
                child: Image.network(
                  avatarUrl!,
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.person, size: 16),
                ),
              )
            : Icon(
                Icons.person,
                size: 16,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
      ),
      label: Text(displayName, style: Theme.of(context).textTheme.bodyMedium),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}
