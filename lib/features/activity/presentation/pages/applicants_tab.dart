import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/features/activity/domain/entities/activity_entity.dart';
import 'package:part_time_pal_2/features/activity/presentation/bloc/activity_bloc.dart';
import 'package:part_time_pal_2/features/activity/presentation/bloc/activity_event.dart';
import 'package:part_time_pal_2/features/activity/presentation/bloc/activity_state.dart';
import 'package:part_time_pal_2/features/activity/presentation/widgets/activity_tile.dart';
import 'package:part_time_pal_2/features/activity/presentation/widgets/empty_activity_state.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_event.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_state.dart';

/// Tab page displaying applicants who applied to the user's jobs.
class ApplicantsTab extends StatefulWidget {
  final String userId;

  const ApplicantsTab({super.key, required this.userId});

  @override
  State<ApplicantsTab> createState() => _ApplicantsTabState();
}

class _ApplicantsTabState extends State<ApplicantsTab> {
  @override
  void initState() {
    super.initState();
    context.read<ActivityBloc>().add(LoadApplicantsRequested(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActivityBloc, ActivityState>(
      builder: (context, state) {
        if (state is ActivityLoading && state.type == ActivityType.applicant) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ApplicantsLoaded) {
          if (state.activities.isEmpty) {
            return const EmptyActivityState(
              message: 'No one has applied to your jobs yet',
              icon: Icons.people_outline,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ActivityBloc>().add(
                RefreshActivityRequested(ActivityType.applicant, widget.userId),
              );
              await Future.delayed(const Duration(seconds: 1));
            },
            child: ListView.builder(
              itemCount: state.activities.length,
              itemBuilder: (context, index) {
                final activity = state.activities[index];
                return ActivityTile(
                  activity: activity,
                  onMessageTap: () => _handleMessageTap(context, activity),
                );
              },
            ),
          );
        }

        if (state is ActivityError && state.type == ActivityType.applicant) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<ActivityBloc>().add(
                      LoadApplicantsRequested(widget.userId),
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _handleMessageTap(BuildContext context, dynamic activity) {
    // Note: For applicants, we need to handle messaging each applicant individually
    // This is a simplified version - in production, you'd want to pass the specific
    // applicant's userId when the message button is tapped
    if (activity.applicants.isNotEmpty) {
      final firstApplicant = activity.applicants.first;
      final chatBloc = context.read<ChatBloc>();

      chatBloc.add(
        CreateOrGetChatRequested(
          userId1: widget.userId,
          userId2: firstApplicant.userId,
          jobId: activity.job.id,
          talentId: null,
        ),
      );

      // Use a single-subscription listener that auto-cancels
      final subscription = chatBloc.stream.listen((state) {
        if (!mounted) return;

        if (state is ChatCreated) {
          context.push('/chat/${state.chat.id}');
        } else if (state is ChatError) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        }
      });

      // Cancel subscription after first relevant state
      chatBloc.stream
          .firstWhere((state) => state is ChatCreated || state is ChatError)
          .then((_) => subscription.cancel());
    }
  }
}
