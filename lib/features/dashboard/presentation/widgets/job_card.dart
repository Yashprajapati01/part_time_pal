import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_border_radius.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_spacing.dart';
import 'package:part_time_pal_2/features/jobs/domain/entities/job_entity.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Job card widget displaying job information
class JobCard extends StatelessWidget {
  final JobEntity job;
  final bool isSaved;
  final VoidCallback onSaveToggle;

  const JobCard({
    super.key,
    required this.job,
    required this.isSaved,
    required this.onSaveToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: DashboardSpacing.cardMargin),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: DashboardBorderRadius.button,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/job/${job.id}'),
          borderRadius: DashboardBorderRadius.button,
          child: Padding(
            padding: const EdgeInsets.all(DashboardSpacing.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with title and save button
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        job.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isSaved ? Icons.favorite : Icons.favorite_border,
                        color: isSaved
                            ? Colors.red
                            : colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                      onPressed: onSaveToggle,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Tags row
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildTag(context, job.category),
                    _buildTag(context, job.schedule),
                  ],
                ),
                const SizedBox(height: 12),

                // Bottom row with budget and time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${job.applicants.length} Applied',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₱${job.budget.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      timeago.format(job.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String text) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: DashboardBorderRadius.chipSmall,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: colorScheme.primary,
        ),
      ),
    );
  }
}
