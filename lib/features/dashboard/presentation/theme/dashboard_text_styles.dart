import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_colors.dart';

/// Text style constants for the dashboard module
class DashboardTextStyles {
  // Header styles
  static const headerTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: DashboardColors.textPrimary,
  );

  static const headerSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: DashboardColors.textSecondary,
  );

  // Card styles
  static const cardTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: DashboardColors.textPrimary,
  );

  static const cardSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: DashboardColors.textSecondary,
  );

  // Body text styles
  static const bodyText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: DashboardColors.textSecondary,
  );

  static const bodyTextBold = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: DashboardColors.textPrimary,
  );

  // Stat value styles
  static const statValue = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: DashboardColors.textPrimary,
  );

  static const statLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: DashboardColors.textSecondary,
  );

  // Job card styles
  static const jobTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: DashboardColors.textPrimary,
  );

  static const jobBudget = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: DashboardColors.primaryOrange,
  );

  static const jobTag = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: DashboardColors.textSecondary,
  );

  // Button styles
  static const buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: DashboardColors.textWhite,
  );

  // Badge styles
  static const badgeText = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: DashboardColors.textWhite,
  );
}
