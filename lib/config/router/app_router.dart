import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/features/auth/presentation/pages/auth_gate.dart';
import 'package:part_time_pal_2/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:part_time_pal_2/features/auth/presentation/pages/login_page.dart';
import 'package:part_time_pal_2/features/auth/presentation/pages/sign_up_page.dart';
import 'package:part_time_pal_2/features/activity/presentation/bloc/activity_bloc.dart';
import 'package:part_time_pal_2/features/activity/presentation/pages/activity_center_page.dart';
import 'package:part_time_pal_2/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:part_time_pal_2/features/chat/presentation/pages/chat_list_page.dart';
import 'package:part_time_pal_2/features/chat/presentation/pages/chat_page.dart';
import 'package:part_time_pal_2/features/home/presentation/pages/home_page.dart';
import 'package:part_time_pal_2/features/jobs/presentation/pages/job_browsing_page.dart';
import 'package:part_time_pal_2/features/jobs/presentation/pages/job_creation_page.dart';
import 'package:part_time_pal_2/features/jobs/presentation/pages/job_details_page.dart';
import 'package:part_time_pal_2/features/jobs/presentation/pages/job_edit_page.dart';
import 'package:part_time_pal_2/features/location/presentation/pages/location_setup_page.dart';
import 'package:part_time_pal_2/features/location/presentation/pages/manual_location_picker_page.dart';
import 'package:part_time_pal_2/features/talent/domain/entities/talent_entity.dart';
import 'package:part_time_pal_2/features/talent/presentation/pages/add_talent_page.dart';
import 'package:part_time_pal_2/features/talent/presentation/pages/edit_talent_page.dart';
import 'package:part_time_pal_2/features/talent/presentation/pages/nearby_talents_page.dart';
import 'package:part_time_pal_2/features/talent/presentation/pages/talent_details_page.dart';
import 'package:part_time_pal_2/features/notifications/presentation/pages/notifications_page.dart';
import 'package:part_time_pal_2/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:part_time_pal_2/features/profile/presentation/pages/profile_page.dart';
import 'package:part_time_pal_2/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const AuthGate()),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/signup', builder: (context, state) => const SignUpPage()),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),

    // Dashboard route
    GoRoute(
      path: '/dashboard',
      builder: (context, state) {
        final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
        return DashboardScreen(userId: userId);
      },
    ),

    // Location routes
    GoRoute(
      path: '/location-setup',
      builder: (context, state) => const LocationSetupPage(),
    ),
    GoRoute(
      path: '/location-picker',
      builder: (context, state) => const ManualLocationPickerPage(),
    ),

    // Talent routes
    GoRoute(
      path: '/talents/nearby',
      builder: (context, state) => const NearbyTalentsPage(),
    ),
    GoRoute(
      path: '/talents/add',
      builder: (context, state) => const AddTalentPage(),
    ),
    GoRoute(
      path: '/talents/details/:id',
      builder: (context, state) {
        final talentId = state.pathParameters['id']!;
        return TalentDetailsPage(talentId: talentId);
      },
    ),
    GoRoute(
      path: '/talents/edit/:id',
      builder: (context, state) {
        final talent = state.extra as TalentEntity;
        return EditTalentPage(talent: talent);
      },
    ),

    // Jobs routes
    GoRoute(
      path: '/jobs',
      builder: (context, state) => const JobBrowsingPage(),
    ),
    GoRoute(
      path: '/jobs/create',
      builder: (context, state) => const JobCreationPage(),
    ),
    GoRoute(
      path: '/job/:id',
      builder: (context, state) {
        final jobId = state.pathParameters['id']!;
        return JobDetailsPage(jobId: jobId);
      },
    ),
    GoRoute(
      path: '/jobs/:id',
      builder: (context, state) {
        final jobId = state.pathParameters['id']!;
        return JobDetailsPage(jobId: jobId);
      },
    ),
    GoRoute(
      path: '/jobs/edit/:id',
      builder: (context, state) {
        final jobId = state.pathParameters['id']!;
        return JobEditPage(jobId: jobId);
      },
    ),

    // Activity Center routes
    GoRoute(
      path: '/activity-center',
      builder: (context, state) {
        final tab = state.uri.queryParameters['tab'];

        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => getIt<ActivityBloc>()),
            BlocProvider(create: (context) => getIt<ChatBloc>()),
          ],
          child: ActivityCenterPage(initialTab: tab),
        );
      },
    ),

    // Chat routes
    GoRoute(
      path: '/chat',
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<ChatBloc>(),
        child: const ChatListPage(),
      ),
    ),
    GoRoute(
      path: '/chat/:chatId',
      builder: (context, state) {
        final chatId = state.pathParameters['chatId']!;
        return BlocProvider(
          create: (context) => getIt<ChatBloc>(),
          child: ChatPage(chatId: chatId),
        );
      },
    ),

    // Notifications route
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsPage(),
    ),

    // Profile route
    GoRoute(
      path: '/profile',
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<ProfileBloc>(),
        child: const ProfilePage(),
      ),
    ),
  ],
);
