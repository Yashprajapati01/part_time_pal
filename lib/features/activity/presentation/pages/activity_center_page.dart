import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:part_time_pal_2/features/activity/presentation/pages/applicants_tab.dart';
import 'package:part_time_pal_2/features/activity/presentation/pages/applied_jobs_tab.dart';
import 'package:part_time_pal_2/features/activity/presentation/pages/hirers_tab.dart';
import 'package:part_time_pal_2/features/activity/presentation/pages/my_hires_tab.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/home/presentation/widgets/bottom_nav_bar.dart';

/// Main page for the Activity Center module.
///
/// Displays a tab-based interface with four sections:
/// - Applied Jobs: Jobs the user has applied to
/// - Hirers: Users who want to hire the user's talents
/// - Applicants: Users who applied to the user's jobs
/// - My Hires: Talents the user has hired
class ActivityCenterPage extends StatefulWidget {
  final String? initialTab;

  const ActivityCenterPage({super.key, this.initialTab});

  @override
  State<ActivityCenterPage> createState() => _ActivityCenterPageState();
}

class _ActivityCenterPageState extends State<ActivityCenterPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    // Determine initial tab index based on initialTab parameter
    int initialIndex = 0;
    if (widget.initialTab != null) {
      switch (widget.initialTab) {
        case 'applicants':
          initialIndex = 2; // Applicants tab
          break;
        case 'hirers':
          initialIndex = 1; // Hirers tab
          break;
        case 'applied':
          initialIndex = 0; // Applied Jobs tab
          break;
        case 'hires':
          initialIndex = 3; // My Hires tab
          break;
      }
    }

    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: initialIndex,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! Authenticated) {
          return Scaffold(
            appBar: AppBar(title: const Text('Activity Center')),
            body: const Center(
              child: Text('Please sign in to view your activities'),
            ),
          );
        }

        final userId = authState.user.id;
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return Scaffold(
          backgroundColor: colorScheme.surface,
          appBar: AppBar(
            title: Text(
              'Activity Center',
              style: TextStyle(
                fontFamily: GoogleFonts.poppins().fontFamily,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(50),
              child: Container(
                color: colorScheme.primary,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: colorScheme.onPrimary,
                  indicatorWeight: 3,
                  labelColor: colorScheme.onPrimary,
                  unselectedLabelColor: colorScheme.onPrimary.withValues(
                    alpha: 0.7,
                  ),
                  labelStyle: TextStyle(
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontFamily: GoogleFonts.poppins().fontFamily,
                    fontWeight: FontWeight.normal,
                    fontSize: 14,
                  ),
                  tabs: const [
                    Tab(icon: Icon(Icons.work_outline), text: 'Applied Jobs'),
                    Tab(
                      icon: Icon(Icons.person_search_outlined),
                      text: 'Hirers',
                    ),
                    Tab(icon: Icon(Icons.people_outline), text: 'Applicants'),
                    Tab(icon: Icon(Icons.handshake_outlined), text: 'My Hires'),
                  ],
                ),
              ),
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              AppliedJobsTab(userId: userId),
              HirersTab(userId: userId),
              ApplicantsTab(userId: userId),
              MyHiresTab(userId: userId),
            ],
          ),
          bottomNavigationBar: const BottomNavBar(currentIndex: 1),
        );
      },
    );
  }
}
