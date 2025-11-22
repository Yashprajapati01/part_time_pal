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

/// Tab page displaying talents that the user has hired.
class MyHiresTab extends StatefulWidget {
  final String userId;

  const MyHiresTab({super.key, required this.userId});

  @override
  State<MyHiresTab> createState() => _MyHiresTabState();
}

class _MyHiresTabState extends State<MyHiresTab> {
  @override
  void initState() {
    super.initState();
    context.read<ActivityBloc>().add(LoadMyHiresRequested(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActivityBloc, ActivityState>(
      builder: (context, state) {
        if (state is ActivityLoading && state.type == ActivityType.myHire) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is MyHiresLoaded) {
          if (state.activities.isEmpty) {
            return const EmptyActivityState(
              message: 'You haven\'t hired any talents yet',
              icon: Icons.handshake_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ActivityBloc>().add(
                RefreshActivityRequested(ActivityType.myHire, widget.userId),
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

        if (state is ActivityError && state.type == ActivityType.myHire) {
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
                      LoadMyHiresRequested(widget.userId),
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
    final chatBloc = context.read<ChatBloc>();

    chatBloc.add(
      CreateOrGetChatRequested(
        userId1: widget.userId,
        userId2: activity.providerUserId,
        jobId: null,
        talentId: activity.talent.id,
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
