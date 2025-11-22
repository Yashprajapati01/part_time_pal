import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';

/// A card widget that displays talent profile information in a list.
///
/// Shows category, subcategory, description, price range, distance,
/// availability indicators, and optional media thumbnail.
class TalentCard extends StatelessWidget {
  final TalentEntity talent;
  final double distance;
  final VoidCallback? onTap;

  const TalentCard({
    super.key,
    required this.talent,
    required this.distance,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Media thumbnail (if available)
              if (talent.mediaUrls.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    talent.mediaUrls.first,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholderImage(context);
                    },
                  ),
                )
              else
                _buildPlaceholderImage(context),

              const SizedBox(width: 16),

              // Talent information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category and subcategory
                    Text(
                      '${talent.category} • ${talent.subCategory}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Description (truncated)
                    Text(
                      talent.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Price range
                    Row(
                      children: [
                        Icon(
                          Icons.attach_money,
                          size: 16,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                        Text(
                          '\$${talent.priceRange.min.toStringAsFixed(0)} - \$${talent.priceRange.max.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Distance
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        Text(
                          '${distance.toStringAsFixed(1)} km away',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Availability indicators
                    Wrap(
                      spacing: 8,
                      children: [
                        _buildAvailabilityChip(
                          context,
                          'Weekdays: ${talent.availability.weekdays}',
                        ),
                        _buildAvailabilityChip(
                          context,
                          'Weekends: ${talent.availability.weekends}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a placeholder image when no media is available
  Widget _buildPlaceholderImage(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.work_outline,
        size: 40,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }

  /// Builds a small chip to display availability information
  Widget _buildAvailabilityChip(BuildContext context, String label) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: colorScheme.onTertiaryContainer,
          fontSize: 11,
        ),
      ),
    );
  }
}
