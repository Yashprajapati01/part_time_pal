import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/widgets/stat_tile.dart';

/// Rating statistics tile
class RatingTile extends StatelessWidget {
  final double averageRating;
  final int totalReviews;

  const RatingTile({
    super.key,
    required this.averageRating,
    required this.totalReviews,
  });

  @override
  Widget build(BuildContext context) {
    return StatTile(
      icon: Icons.star,
      value: totalReviews == 0 ? '-' : averageRating.toStringAsFixed(1),
      label: totalReviews == 0 ? 'No ratings yet' : '$totalReviews reviews',
      iconColor: Colors.amber,
    );
  }
}
