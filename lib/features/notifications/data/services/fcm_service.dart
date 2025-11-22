import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class FcmService {
  final FirebaseMessaging messaging;
  final FirebaseFirestore firestore;
  final FlutterLocalNotificationsPlugin localNotifications;

  FcmService(this.messaging, this.firestore, this.localNotifications);

  /// Get FCM token
  Future<String?> getToken() async {
    try {
      final token = await messaging.getToken();
      return token;
    } catch (e) {
      throw Exception('Failed to get FCM token: $e');
    }
  }

  /// Request notification permissions
  Future<bool> requestPermission() async {
    try {
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      throw Exception('Failed to request permission: $e');
    }
  }

  /// Save FCM token to Firestore
  Future<void> saveTokenToFirestore(String userId, String token) async {
    try {
      await firestore.collection('users').doc(userId).update({
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to save FCM token to Firestore: $e');
    }
  }

  /// Initialize local notifications
  Future<void> initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap from local notification
        print('🔔 Local notification tapped: ${details.payload}');
      },
    );

    // Create notification channel for Android
    const androidChannel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.high,
    );

    await localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(androidChannel);
  }

  /// Show local notification for foreground messages
  Future<void> showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final android = message.notification?.android;

    if (notification != null) {
      await localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription:
                'This channel is used for important notifications.',
            importance: Importance.high,
            priority: Priority.high,
            icon: android?.smallIcon ?? '@drawable/ic_notification',
            largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: message.data.toString(),
      );
    }
  }

  /// Configure foreground message handler
  void configureForegroundHandler(void Function(RemoteMessage) onMessage) {
    FirebaseMessaging.onMessage.listen((message) {
      // Show local notification
      showLocalNotification(message);
      // Call the original handler
      onMessage(message);
    });
  }

  /// Configure background message handler
  static Future<void> configureBackgroundHandler(
    Future<void> Function(RemoteMessage) handler,
  ) async {
    FirebaseMessaging.onBackgroundMessage(handler);
  }

  /// Configure notification tap handler
  void configureNotificationTapHandler(void Function(RemoteMessage) onTap) {
    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(onTap);

    // Handle notification tap when app is terminated
    messaging.getInitialMessage().then((message) {
      if (message != null) {
        onTap(message);
      }
    });
  }

  /// Listen for token refresh
  Stream<String> onTokenRefresh() {
    return messaging.onTokenRefresh;
  }
}
