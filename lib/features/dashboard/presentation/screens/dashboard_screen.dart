import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/features/activity/presentation/bloc/activity_bloc.dart';
import 'package:part_time_pal_2/features/activity/presentation/pages/applicants_tab.dart';
import 'package:part_time_pal_2/features/activity/presentation/pages/applied_jobs_tab.dart';
import 'package:part_time_pal_2/features/activity/presentation/pages/hirers_tab.dart';
import 'package:part_time_pal_2/features/activity/presentation/pages/my_hires_tab.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/theme/dashboard_spacing.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/widgets/completion_gauge.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/widgets/earnings_card.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/widgets/jobs_completed_tile.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/widgets/rating_tile.dart';
import 'package:part_time_pal_2/features/home/presentation/widgets/bottom_nav_bar.dart';

/// Main dashboard screen
class DashboardScreen extends StatelessWidget {
  final String userId;

  const DashboardScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<DashboardCubit>()..loadDashboard(userId),
        ),
        BlocProvider(create: (context) => getIt<ActivityBloc>()),
        BlocProvider(create: (context) => getIt<ChatBloc>()),
      ],
      child: _DashboardScreenContent(userId: userId),
    );
  }
}

class _DashboardScreenContent extends StatefulWidget {
  final String userId;

  const _DashboardScreenContent({required this.userId});

  @override
  State<_DashboardScreenContent> createState() =>
      _DashboardScreenContentState();
}

class _DashboardScreenContentState extends State<_DashboardScreenContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: BlocConsumer<DashboardCubit, DashboardState>(
        listener: (context, state) {
          if (state is DashboardPinError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
            // Return to loaded state
            context.read<DashboardCubit>().loadDashboard(widget.userId);
          }
        },
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DashboardError) {
            return _buildErrorState(context, state.message);
          }

          if (state is DashboardLoaded) {
            return _buildLoadedState(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DashboardSpacing.screenPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.error),
            const SizedBox(height: DashboardSpacing.sectionSpacing),
            const Text(
              'Oops! Something went wrong',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: DashboardSpacing.elementSpacing),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: DashboardSpacing.sectionSpacing),
            ElevatedButton(
              onPressed: () =>
                  context.read<DashboardCubit>().loadDashboard(widget.userId),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedState(BuildContext context, DashboardLoaded state) {
    final data = state.data;
    final userProfile = data.userProfile;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          // Overview section as sliver
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(DashboardSpacing.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Overview section
                  const Text(
                    'Overview',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: DashboardSpacing.cardSpacing),

                  // Completion gauge and stats tiles
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CompletionGauge(
                        completionPercent: userProfile.completionPercent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          children: [
                            RatingTile(
                              averageRating: userProfile.averageRating,
                              totalReviews: userProfile.totalReviews,
                            ),
                            const SizedBox(height: 8),
                            JobsCompletedTile(
                              jobsCompleted: userProfile.jobsCompleted,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Earnings card (full width)
                  EarningsCard(
                    totalEarnings: userProfile.totalEarnings,
                    isVisible: state.earningsVisible,
                    onAuthSuccess: () {
                      context.read<DashboardCubit>().revealEarnings();
                    },
                    onToggleVisibility: () {
                      context.read<DashboardCubit>().toggleEarnings();
                    },
                  ),
                ],
              ),
            ),
          ),

          // Sticky tabs
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyTabBarDelegate(
              TabBar(
                controller: _tabController,
                isScrollable: false,
                indicatorColor: colorScheme.primary,
                indicatorWeight: 3,
                labelColor: colorScheme.primary,
                unselectedLabelColor: colorScheme.onSurfaceVariant,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.normal,
                  fontSize: 13,
                ),
                tabs: const [
                  Tab(text: 'Applied'),
                  Tab(text: 'Hirers'),
                  Tab(text: 'Applicants'),
                  Tab(text: 'Hires'),
                ],
              ),
              colorScheme.surface,
            ),
          ),
        ];
      },
      body: TabBarView(
        controller: _tabController,
        children: [
          AppliedJobsTab(userId: widget.userId),
          HirersTab(userId: widget.userId),
          ApplicantsTab(userId: widget.userId),
          MyHiresTab(userId: widget.userId),
        ],
      ),
    );
  }
}

/// Delegate for sticky tab bar
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color backgroundColor;

  _StickyTabBarDelegate(this.tabBar, this.backgroundColor);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: backgroundColor, child: tabBar);
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return tabBar != oldDelegate.tabBar ||
        backgroundColor != oldDelegate.backgroundColor;
  }
}
