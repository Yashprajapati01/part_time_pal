import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/core/utils/distance_calculator.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_bloc.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_event.dart';
import 'package:part_time_pal_2/features/jobs/presentation/bloc/job_state.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_bloc.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_state.dart';

/// Page for displaying detailed information about a job posting.
///
/// Shows all job fields and provides action buttons based on user role.
class JobDetailsPage extends StatelessWidget {
  final String jobId;

  const JobDetailsPage({super.key, required this.jobId});

  void _showDeleteConfirmation(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Job'),
        content: const Text(
          'Are you sure you want to delete this job? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<JobBloc>().add(
                DeleteJobRequested(jobId: jobId, userId: userId),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<JobBloc>()..add(LoadJobDetailsRequested(jobId)),
      child: Scaffold(
        appBar: AppBar(title: const Text('Job Details')),
        body: BlocConsumer<JobBloc, JobState>(
          listener: (context, state) {
            if (state is JobDeleted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Job deleted successfully')),
              );
              context.go('/jobs');
            } else if (state is JobApplied) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Application submitted!')),
              );
              // Reload job details to show updated applicant count
              context.read<JobBloc>().add(LoadJobDetailsRequested(jobId));
            } else if (state is JobError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is JobLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is! JobDetailsLoaded) {
              return const Center(child: Text('Failed to load job details'));
            }

            final job = state.job;
            final authState = context.read<AuthBloc>().state;
            final locationState = context.read<LocationBloc>().state;

            final currentUserId = authState is Authenticated
                ? authState.user.id
                : null;
            final isOwner = currentUserId == job.postedBy;
            final hasApplied =
                currentUserId != null && job.applicants.contains(currentUserId);

            double? distance;
            if (locationState is LocationLoaded) {
              distance = DistanceCalculator.haversine(
                locationState.location.latitude,
                locationState.location.longitude,
                job.location.latitude,
                job.location.longitude,
              );
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Card
                  Card(
                    margin: EdgeInsets.zero,
                    shape: const RoundedRectangleBorder(),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            job.title,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),

                          // Category and Status
                          Wrap(
                            spacing: 8,
                            children: [
                              Chip(
                                label: Text(job.category),
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                              ),
                              Chip(
                                label: Text(job.status.toUpperCase()),
                                backgroundColor: _getStatusColor(job.status),
                                labelStyle: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Budget Section
                  ListTile(
                    leading: const Icon(Icons.attach_money),
                    title: const Text('Budget'),
                    subtitle: Text(
                      '\$${job.budget.toStringAsFixed(0)}${job.negotiable ? ' (Negotiable)' : ''}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Divider(),

                  // Schedule Section
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: const Text('Schedule'),
                    subtitle: Text(job.schedule),
                  ),
                  const Divider(),

                  // Description Section
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Description',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(job.description),
                      ],
                    ),
                  ),
                  const Divider(),

                  // Distance Section
                  if (distance != null)
                    ListTile(
                      leading: const Icon(Icons.location_on),
                      title: const Text('Distance'),
                      subtitle: Text('${distance.toStringAsFixed(1)} km away'),
                    ),
                  if (distance != null) const Divider(),

                  // Applicants Section
                  if (isOwner && job.applicants.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Applicants (${job.applicants.length})',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Card(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Visit Activity Center to view and message applicants',
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        context.push('/activity-center'),
                                    child: const Text('Go'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                  ] else if (!isOwner) ...[
                    ListTile(
                      leading: const Icon(Icons.people),
                      title: const Text('Applicants'),
                      subtitle: Text('${job.applicants.length} people applied'),
                    ),
                    const Divider(),
                  ],

                  // Posted Date
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Posted'),
                    subtitle: Text(
                      '${job.createdAt.day}/${job.createdAt.month}/${job.createdAt.year}',
                    ),
                  ),

                  // Action Buttons
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isOwner) ...[
                          ElevatedButton.icon(
                            onPressed: () => context.push('/jobs/edit/$jobId'),
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit Job'),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () => _showDeleteConfirmation(
                              context,
                              currentUserId!,
                            ),
                            icon: const Icon(Icons.delete),
                            label: const Text('Delete Job'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          ),
                        ] else if (currentUserId != null) ...[
                          if (hasApplied)
                            ElevatedButton.icon(
                              onPressed: null,
                              icon: const Icon(Icons.check),
                              label: const Text('Applied'),
                            )
                          else if (job.status == 'open')
                            ElevatedButton.icon(
                              onPressed: () {
                                context.read<JobBloc>().add(
                                  ApplyToJobRequested(
                                    jobId: jobId,
                                    userId: currentUserId,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.send),
                              label: const Text('Apply Now'),
                            )
                          else
                            ElevatedButton.icon(
                              onPressed: null,
                              icon: const Icon(Icons.block),
                              label: Text('Job ${job.status}'),
                            ),
                        ] else
                          ElevatedButton(
                            onPressed: () => context.go('/'),
                            child: const Text('Login to Apply'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'hired':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }
}
