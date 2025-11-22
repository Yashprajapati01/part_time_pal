import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_bloc.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_event.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_state.dart';
import 'package:part_time_pal_2/features/talent/presentation/widgets/talent_form.dart';

/// Page for editing an existing talent profile.
///
/// Validates ownership before allowing edits and provides
/// options to update or toggle talent status.
class EditTalentPage extends StatefulWidget {
  final TalentEntity talent;

  const EditTalentPage({super.key, required this.talent});

  @override
  State<EditTalentPage> createState() => _EditTalentPageState();
}

class _EditTalentPageState extends State<EditTalentPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<TalentBloc>(),
      child: _EditTalentView(talent: widget.talent),
    );
  }
}

class _EditTalentView extends StatelessWidget {
  final TalentEntity talent;

  const _EditTalentView({required this.talent});

  void _showToggleStatusDialog(BuildContext context, String currentStatus) {
    final newStatus = currentStatus == 'active' ? 'inactive' : 'active';
    final action = currentStatus == 'active' ? 'Deactivate' : 'Activate';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$action Talent?'),
        content: Text(
          currentStatus == 'active'
              ? 'Your talent will be hidden from search results. You can reactivate it anytime.'
              : 'Your talent will be visible in search results again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TalentBloc>().add(
                ToggleTalentStatusRequested(
                  talentId: talent.id,
                  newStatus: newStatus,
                ),
              );
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: currentStatus == 'active'
                  ? Colors.orange
                  : Colors.green,
            ),
            child: Text(action),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Talent'),
        elevation: 0,
        actions: [
          // Toggle status button
          IconButton(
            onPressed: () => _showToggleStatusDialog(context, talent.status),
            icon: Icon(
              talent.status == 'active'
                  ? Icons.visibility_off
                  : Icons.visibility,
            ),
            tooltip: talent.status == 'active' ? 'Deactivate' : 'Activate',
          ),
        ],
      ),
      body: BlocListener<TalentBloc, TalentState>(
        listener: (context, state) {
          if (state is TalentFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is TalentUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Talent updated successfully!'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop();
          } else if (state is TalentInitial) {
            // Status was toggled successfully
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  talent.status == 'active'
                      ? 'Talent deactivated'
                      : 'Talent activated',
                ),
                backgroundColor: Colors.blue,
              ),
            );
            context.pop();
          }
        },
        child: BlocBuilder<TalentBloc, TalentState>(
          builder: (context, talentState) {
            if (talentState is TalentLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // Get auth state to validate ownership
            final authState = context.watch<AuthBloc>().state;
            if (authState is! Authenticated) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    const Text('You must be logged in to edit a talent'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('Go to Login'),
                    ),
                  ],
                ),
              );
            }

            // Validate ownership
            if (talent.userId != authState.user.id) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 64,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'You can only edit your own talents',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                // Status indicator
                if (talent.status == 'inactive')
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: Colors.orange[100],
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.visibility_off, color: Colors.orange[900]),
                        const SizedBox(width: 8),
                        Text(
                          'This talent is currently inactive',
                          style: TextStyle(
                            color: Colors.orange[900],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: TalentForm(
                    initialTalent: talent,
                    userLocation: talent.location,
                    userId: authState.user.id,
                    onSubmit: (updatedTalent) {
                      context.read<TalentBloc>().add(
                        UpdateTalentRequested(updatedTalent),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
