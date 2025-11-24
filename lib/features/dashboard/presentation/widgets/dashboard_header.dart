import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_colors.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_spacing.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_text_styles.dart';

/// Dashboard header widget with gradient background, avatar, location, and notifications
class DashboardHeader extends StatelessWidget {
  final String? avatarUrl;
  final String city;
  final int unreadNotifications;

  const DashboardHeader({
    super.key,
    this.avatarUrl,
    required this.city,
    required this.unreadNotifications,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [DashboardColors.gradientStart, DashboardColors.gradientEnd],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        DashboardSpacing.screenPadding,
        48,
        DashboardSpacing.screenPadding,
        DashboardSpacing.cardPadding,
      ),
      child: Row(
        children: [
          // Avatar
          GestureDetector(
            onTap: () => context.push('/profile'),
            child: CircleAvatar(
              radius: DashboardSpacing.avatarSize / 2,
              backgroundImage: avatarUrl != null
                  ? NetworkImage(avatarUrl!)
                  : null,
              backgroundColor: DashboardColors.primaryOrange.withValues(
                alpha: 0.2,
              ),
              child: avatarUrl == null
                  ? const Icon(
                      Icons.person,
                      size: 28,
                      color: DashboardColors.primaryOrange,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: DashboardSpacing.elementSpacing),

          // Location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Current Location',
                  style: DashboardTextStyles.headerSubtitle.copyWith(
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: DashboardColors.primaryOrange,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        city,
                        style: DashboardTextStyles.bodyTextBold,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Notification bell
          GestureDetector(
            onTap: () => context.push('/notifications'),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: DashboardColors.cardBackground.withValues(
                      alpha: 0.5,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_outlined,
                    size: DashboardSpacing.iconSize,
                    color: DashboardColors.textPrimary,
                  ),
                ),
                if (unreadNotifications > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: DashboardColors.error,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        unreadNotifications > 99
                            ? '99+'
                            : unreadNotifications.toString(),
                        style: DashboardTextStyles.badgeText,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
