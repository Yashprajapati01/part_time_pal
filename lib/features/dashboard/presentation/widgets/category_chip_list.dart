import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_border_radius.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_colors.dart';

/// Category chips list widget
class CategoryChipList extends StatelessWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const CategoryChipList({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  static const List<Map<String, dynamic>> categories = [
    {'name': 'All', 'icon': Icons.apps},
    {'name': 'Surveys', 'icon': Icons.poll},
    {'name': 'IT Service', 'icon': Icons.computer},
    {'name': 'Tuition', 'icon': Icons.school},
    {'name': 'Delivery', 'icon': Icons.delivery_dining},
    {'name': 'Cleaning', 'icon': Icons.cleaning_services},
    {'name': 'Photography', 'icon': Icons.camera_alt},
    {'name': 'Writing', 'icon': Icons.edit},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category['name'];

          return _CategoryChip(
            label: category['name'] as String,
            icon: category['icon'] as IconData,
            isSelected: isSelected,
            onTap: () => onCategorySelected(category['name'] as String),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: DashboardBorderRadius.chip,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? DashboardColors.primaryOrange
                : DashboardColors.cardBackground,
            borderRadius: DashboardBorderRadius.chip,
            border: Border.all(
              color: isSelected
                  ? DashboardColors.primaryOrange
                  : DashboardColors.borderLight,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? DashboardColors.textWhite
                    : DashboardColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? DashboardColors.textWhite
                      : DashboardColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
