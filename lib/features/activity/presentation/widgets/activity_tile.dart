import 'package:flutter/material.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/activity_entity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applicant_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/applied_job_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/hirer_activity.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/my_hire_activity.dart';
import 'package:part_time_pal_2/features/activity/presentation/widgets/user_chip.dart';

/// A reusable widget that displays a single activity item.
///
/// Renders different layouts based on the activity type (job or talent).
class ActivityTile extends StatelessWidget {
  final ActivityEntity activity;
  final VoidCallback onMessageTap;
  final String? selectedApplicantId; // For applicant activities

  const ActivityTile({
    super.key,
    required this.activity,
    required this.onMessageTap,
    this.selectedApplicantId,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: switch (activity.type) {
          ActivityType.appliedJob => _buildAppliedJobLayout(context),
          ActivityType.hirer => _buildHirerLayout(context),
          ActivityType.applicant => _buildApplicantLayout(context),
          ActivityType.myHire => _buildMyHireLayout(context),
        },
      ),
    );
  }

  Widget _buildAppliedJobLayout(BuildContext context) {
    final appliedJob = activity as AppliedJobActivity;
    final job = appliedJob.job;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          job.title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          job.description.length > 100
              ? '${job.description.substring(0, 100)}...'
              : job.description,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Theme.of(context).colorScheme.primary,
            ),
            Text(
              '\$${job.budget.toStringAsFixed(2)}${job.negotiable ? ' (Negotiable)' : ''}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 16),
            Icon(
              Icons.location_on,
              size: 16,
              color: Theme.of(context).colorScheme.secondary,
            ),
            Expanded(
              child: Text(
                '${job.location.latitude.toStringAsFixed(4)}, ${job.location.longitude.toStringAsFixed(4)}',
                style: Theme.of(context).textTheme.bodySmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            UserChip(
              userId: appliedJob.posterUserId,
              displayName: appliedJob.posterName,
            ),
            ElevatedButton.icon(
              onPressed: onMessageTap,
              icon: const Icon(Icons.message, size: 18),
              label: const Text('Message'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHirerLayout(BuildContext context) {
    final hirer = activity as HirerActivity;
    final talent = hirer.talent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Chip(
              label: Text(talent.category),
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            ),
            const SizedBox(width: 8),
            Text(
              talent.subCategory,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          talent.description.length > 100
              ? '${talent.description.substring(0, 100)}...'
              : talent.description,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Theme.of(context).colorScheme.primary,
            ),
            Text(
              '\$${talent.priceRange.min.toStringAsFixed(2)} - \$${talent.priceRange.max.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            UserChip(userId: hirer.hirerUserId, displayName: hirer.hirerName),
            ElevatedButton.icon(
              onPressed: onMessageTap,
              icon: const Icon(Icons.message, size: 18),
              label: const Text('Message'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildApplicantLayout(BuildContext context) {
    final applicant = activity as ApplicantActivity;
    final job = applicant.job;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          job.title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          job.description.length > 100
              ? '${job.description.substring(0, 100)}...'
              : job.description,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.people,
              size: 16,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 4),
            Text(
              '${applicant.applicants.length} applicant${applicant.applicants.length != 1 ? 's' : ''}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        if (applicant.applicants.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            'Applicants:',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...applicant.applicants.map(
            (info) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  UserChip(userId: info.userId, displayName: info.name),
                  TextButton.icon(
                    onPressed: () {
                      // This will be handled by the parent widget
                      // passing the applicant's userId
                      onMessageTap();
                    },
                    icon: const Icon(Icons.message, size: 16),
                    label: const Text('Message'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMyHireLayout(BuildContext context) {
    final myHire = activity as MyHireActivity;
    final talent = myHire.talent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Chip(
              label: Text(talent.category),
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            ),
            const SizedBox(width: 8),
            Text(
              talent.subCategory,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          talent.description.length > 100
              ? '${talent.description.substring(0, 100)}...'
              : talent.description,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Theme.of(context).colorScheme.primary,
            ),
            Text(
              '\$${talent.priceRange.min.toStringAsFixed(2)} - \$${talent.priceRange.max.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            UserChip(
              userId: myHire.providerUserId,
              displayName: myHire.providerName,
            ),
            ElevatedButton.icon(
              onPressed: onMessageTap,
              icon: const Icon(Icons.message, size: 18),
              label: const Text('Message'),
            ),
          ],
        ),
      ],
    );
  }
}
