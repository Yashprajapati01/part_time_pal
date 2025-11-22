import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:part_time_pal_2/config/di/injection.dart';
import 'package:part_time_pal_2/config/router/app_router.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:part_time_pal_2/features/auth/presentation/bloc/auth_state.dart';
import 'package:part_time_pal_2/features/location/presentation/bloc/location_bloc.dart';
import 'package:part_time_pal_2/features/talent/presentation/bloc/talent_bloc.dart';
import 'package:part_time_pal_2/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:part_time_pal_2/features/notifications/presentation/bloc/notification_event.dart';
import 'package:part_time_pal_2/features/notifications/data/services/fcm_service.dart';

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print(
    '🔔 [Background] Notification received: ${message.notification?.title}',
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  configureDependencies();

  // Initialize local notifications
  final fcmService = getIt<FcmService>();
  await fcmService.initializeLocalNotifications();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _setupFCMListeners();
  }

  void _setupFCMListeners() {
    final fcmService = getIt<FcmService>();

    // Configure foreground message handler (will show local notifications)
    fcmService.configureForegroundHandler((message) {
      print(
        '🔔 [Foreground] Notification received: ${message.notification?.title}',
      );
      print('🔔 [Foreground] Body: ${message.notification?.body}');
      print('🔔 [Foreground] Data: ${message.data}');
    });


    // Configure notification tap handler
    fcmService.configureNotificationTapHandler((message) {
      print('🔔 [Tap] Notification tapped: ${message.data}');
      // Handle navigation here if needed
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<AuthBloc>()),
        BlocProvider(create: (context) => getIt<LocationBloc>()),
        BlocProvider(create: (context) => getIt<TalentBloc>()),
        BlocProvider(
          create: (context) =>
              getIt<NotificationBloc>()..add(InitializeFcmEvent()),
        ),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          // Save FCM token when user is authenticated
          if (state is Authenticated) {
            context.read<NotificationBloc>().add(
              SaveFcmTokenEvent(state.user.id),
            );
          }
        },
        child: MaterialApp.router(
          title: 'PartTimePal',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6D6FFD),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6D6FFD),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          routerConfig: router,
        ),
      ),
    );
  }
}
