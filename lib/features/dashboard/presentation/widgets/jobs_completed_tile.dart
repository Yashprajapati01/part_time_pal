import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/widgets/stat_tile.dart';

/// Jobs completed statistics tile
class JobsCompletedTile extends StatelessWidget {
  final int jobsCompleted;

  const JobsCompletedTile({super.key, required this.jobsCompleted});

  @override
  Widget build(BuildContext context) {
    return StatTile(
      icon: Icons.work_outline,
      value: jobsCompleted.toString(),
      label: 'Jobs Completed',
      iconColor: Colors.green,
    );
  }
}
