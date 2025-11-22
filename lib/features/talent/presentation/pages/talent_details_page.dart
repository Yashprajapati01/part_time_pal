import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/core/utils/distance_calculator.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_bloc.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_state.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_bloc.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_event.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_state.dart';

/// Page for displaying detailed information about a talent profile.
///
/// Shows all talent fields and provides action buttons based on user role.
class TalentDetailsPage extends StatelessWidget {
  final String talentId;

  const TalentDetailsPage({super.key, required this.talentId});

  void _showDeleteConfirmation(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Talent'),
        content: const Text(
          'Are you sure you want to delete this talent profile? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<TalentBloc>().add(
                DeleteTalentRequested(talentId: talentId, userId: userId),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showHireDialog(BuildContext context, String talentId, String userId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Contact Talent'),
        content: const Text('Send a contact request to this talent provider?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<TalentBloc>().add(
                HireTalentRequested(talentId: talentId, userId: userId),
              );
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<TalentBloc>()..add(LoadTalentDetailsRequested(talentId)),
      child: Scaffold(
        appBar: AppBar(title: const Text('Talent Details')),
        body: BlocConsumer<TalentBloc, TalentState>(
          listener: (context, state) {
            if (state is TalentDeleted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Talent deleted successfully')),
              );
              context.go('/talents');
            } else if (state is TalentHired) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Contact request sent!')),
              );
              // Reload talent details to show updated hirer count
              context.read<TalentBloc>().add(
                LoadTalentDetailsRequested(talentId),
              );
            } else if (state is TalentFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is TalentLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is! TalentDetailsLoaded) {
              return const Center(child: Text('Failed to load talent details'));
            }

            final talent = state.talent;
            final authState = context.read<AuthBloc>().state;
            final locationState = context.read<LocationBloc>().state;

            final currentUserId = authState is Authenticated
                ? authState.user.id
                : null;
            final isOwner = currentUserId == talent.userId;
            final hasHired =
                currentUserId != null && talent.hirers.contains(currentUserId);

            double? distance;
            if (locationState is LocationLoaded) {
              distance = DistanceCalculator.haversine(
                locationState.location.latitude,
                locationState.location.longitude,
                talent.location.latitude,
                talent.location.longitude,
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
                          // Category and Subcategory
                          Text(
                            '${talent.category} • ${talent.subCategory}',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),

                          // Status Chip
                          Chip(
                            label: Text(talent.status.toUpperCase()),
                            backgroundColor: _getStatusColor(talent.status),
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Price Range Section
                  ListTile(
                    leading: const Icon(Icons.attach_money),
                    title: const Text('Price Range'),
                    subtitle: Text(
                      '\$${talent.priceRange.min.toStringAsFixed(0)} - \$${talent.priceRange.max.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
                        Text(talent.description),
                      ],
                    ),
                  ),
                  const Divider(),

                  // Availability Section
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Weekdays'),
                    subtitle: Text(talent.availability.weekdays),
                  ),
                  ListTile(
                    leading: const Icon(Icons.weekend),
                    title: const Text('Weekends'),
                    subtitle: Text(talent.availability.weekends),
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

                  // Hirers Section (only visible to owner)
                  if (isOwner && talent.hirers.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Contact Requests (${talent.hirers.length})',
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
                                      'Visit Activity Center to view and message people interested in hiring you',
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
                  ] else if (isOwner) ...[
                    ListTile(
                      leading: const Icon(Icons.people),
                      title: const Text('Contact Requests'),
                      subtitle: const Text('No requests yet'),
                    ),
                    const Divider(),
                  ],

                  // Media Section
                  if (talent.mediaUrls.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Media',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 120,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: talent.mediaUrls.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      talent.mediaUrls[index],
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                  ],

                  // Posted Date
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Posted'),
                    subtitle: Text(
                      '${talent.createdAt.day}/${talent.createdAt.month}/${talent.createdAt.year}',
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
                            onPressed: () => context.push(
                              '/talents/edit/$talentId',
                              extra: talent,
                            ),
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit Talent'),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () => _showDeleteConfirmation(
                              context,
                              currentUserId!,
                            ),
                            icon: const Icon(Icons.delete),
                            label: const Text('Delete Talent'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                          ),
                        ] else if (currentUserId != null) ...[
                          if (hasHired)
                            ElevatedButton.icon(
                              onPressed: null,
                              icon: const Icon(Icons.check),
                              label: const Text('Request Sent'),
                            )
                          else if (talent.status == 'active')
                            ElevatedButton.icon(
                              onPressed: () => _showHireDialog(
                                context,
                                talentId,
                                currentUserId,
                              ),
                              icon: const Icon(Icons.handshake),
                              label: const Text('Hire / Contact'),
                            )
                          else
                            ElevatedButton.icon(
                              onPressed: null,
                              icon: const Icon(Icons.block),
                              label: Text('Talent ${talent.status}'),
                            ),
                        ] else
                          ElevatedButton(
                            onPressed: () => context.go('/'),
                            child: const Text('Login to Hire'),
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
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      case 'busy':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}
