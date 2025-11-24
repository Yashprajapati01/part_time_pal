import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_border_radius.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_spacing.dart';

/// Dashboard search bar widget
class DashboardSearchBar extends StatelessWidget {
  const DashboardSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: DashboardBorderRadius.searchBar,
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/jobs'),
          borderRadius: DashboardBorderRadius.searchBar,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DashboardSpacing.cardPadding,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  color: colorScheme.onSurfaceVariant,
                  size: 22,
                ),
                const SizedBox(width: DashboardSpacing.elementSpacing),
                Expanded(
                  child: Text(
                    'Search for Jobs',
                    style: TextStyle(
                      fontSize: 15,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.tune,
                    color: colorScheme.onSurfaceVariant,
                    size: 22,
                  ),
                  onPressed: () {
                    // Show filter modal
                    _showFilterModal(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showFilterModal(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(DashboardSpacing.cardPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter Jobs',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: DashboardSpacing.sectionSpacing),
            // Add filter options here
            const Text('Filter options coming soon...'),
            const SizedBox(height: DashboardSpacing.sectionSpacing),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: DashboardBorderRadius.button,
                  ),
                ),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
