import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../app/app_router.dart';
import '../models/notification_model.dart';
import '../providers/notification_provider.dart';
import '../services/notification_sound_service.dart';

/// Top-level background message handler for Firebase Cloud Messaging.
/// This must be a top-level function to work when the app is in the background or terminated.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Handling a background message: ${message.messageId}");
  // Note: We cannot easily access providers here as the app context might not be fully initialized.
  // The system will handle the push notification display if it contains a 'notification' object.
}

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _localPlugin = FlutterLocalNotificationsPlugin();
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // Android Channel IDs
  static const String channelOrder = "kscos_order_updates";
  static const String channelPayment = "kscos_payment_alerts";
  static const String channelPromo = "kscos_promotions";
  static const String channelEmergency = "kscos_emergency";
  static const String channelSystem = "kscos_system";

  /// Initialize all notification services
  static Future<void> init() async {
    try {
      // 1. Initialize Timezones for scheduling
      tz.initializeTimeZones();

      // 2. Local Notifications Initialization
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localPlugin.initialize(
        settings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // 3. Create Android Channels
      await _createNotificationChannels();

      // 4. Firebase Messaging Setup
      await _setupFirebaseMessaging();

      debugPrint("Notification Service Initialized Successfully");
    } catch (e) {
      debugPrint("Notification Service Initialization Failed: $e");
    }
  }

  /// Setup Firebase Messaging Listeners
  static Future<void> _setupFirebaseMessaging() async {
    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("Foreground message received: ${message.notification?.title}");
      _handleRemoteMessage(message, isForeground: true);
    });

    // Handle interaction when app is in background but not terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("Notification opened from background: ${message.data}");
      _handleNotificationPayload(message.data);
    });

    // Check if app was opened from a terminated state via notification
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      debugPrint("App opened from terminated state via notification");
      _handleNotificationPayload(initialMessage.data);
    }

    // Get FCM Token for server-side push
    String? token = await _fcm.getToken();
    debugPrint("FCM Token: $token");
  }

  /// Request Permissions (Android 13+ and iOS)
  static Future<void> requestPermissions() async {
    // Firebase Permissions
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted notification permission');
    }

    // Android 13+ Specific
    if (Platform.isAndroid) {
      final androidPlugin =
          _localPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      
      await androidPlugin?.requestNotificationsPermission();
      // For exact alarms (Android 12+)
      await androidPlugin?.requestExactAlarmsPermission();
    }
  }

  /// Create specialized Android Notification Channels
  static Future<void> _createNotificationChannels() async {
    if (!Platform.isAndroid) return;

    final androidPlugin =
        _localPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    final List<AndroidNotificationChannel> channels = [
      const AndroidNotificationChannel(
        channelOrder,
        'Order Updates',
        description: 'Real-time updates on your food preparation and delivery.',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      ),
      const AndroidNotificationChannel(
        channelPayment,
        'Payment Notifications',
        description: 'Important alerts regarding your transactions and refunds.',
        importance: Importance.high,
        playSound: true,
      ),
      const AndroidNotificationChannel(
        channelPromo,
        'Promotions & Offers',
        description: 'Exclusive campus deals and combo offers.',
        importance: Importance.defaultImportance,
      ),
      const AndroidNotificationChannel(
        channelEmergency,
        'Emergency Alerts',
        description: 'Critical campus food safety or canteen availability alerts.',
        importance: Importance.max,
        enableLights: true,
        ledColor: Colors.red,
      ),
      const AndroidNotificationChannel(
        channelSystem,
        'System Notifications',
        description: 'App updates and system maintenance info.',
        importance: Importance.low,
      ),
    ];

    for (var channel in channels) {
      await androidPlugin?.createNotificationChannel(channel);
    }
  }

  /// Handle incoming FCM message
  static void _handleRemoteMessage(RemoteMessage message, {required bool isForeground}) {
    RemoteNotification? notification = message.notification;

    if (notification != null && isForeground) {
      // Show local notification if app is in foreground
      showNotification(
        id: notification.hashCode,
        title: notification.title ?? "KSCOS Alert",
        body: notification.body ?? "",
        payload: jsonEncode(message.data),
        channelId: _getChannelIdFromData(message.data),
      );

      // Play specific sound based on type in data
      _playMessageSound(message.data['type']);
    }

    // Add to notification history
    _saveToHistory(message);
  }

  /// Helper to get correct channel ID from payload
  static String _getChannelIdFromData(Map<String, dynamic> data) {
    String type = data['type'] ?? '';
    switch (type) {
      case 'order':
      case 'ready':
        return channelOrder;
      case 'payment':
        return channelPayment;
      case 'promo':
        return channelPromo;
      case 'emergency':
        return channelEmergency;
      default:
        return channelSystem;
    }
  }

  /// Play sound based on notification type
  static void _playMessageSound(String? type) {
    switch (type) {
      case 'order':
        NotificationSoundService.playOrderSound();
        break;
      case 'ready':
        NotificationSoundService.playReadySound();
        break;
      case 'ai':
        NotificationSoundService.playAISound();
        break;
      case 'offer':
        NotificationSoundService.playOfferSound();
        break;
      case 'alert':
      case 'emergency':
        NotificationSoundService.playAlertSound();
        break;
    }
  }

  /// Save notification to local history provider
  static void _saveToHistory(RemoteMessage message) {
    if (AppRouter.navigatorKey.currentContext == null) return;

    final provider = Provider.of<NotificationProvider>(
      AppRouter.navigatorKey.currentContext!,
      listen: false,
    );

    String typeStr = message.data['type'] ?? 'system';

    provider.addNotification(
      NotificationModel.empty().copyWith(
        id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: message.notification?.title ?? "Notification",
        message: message.notification?.body ?? "",
        sentAt: DateTime.now(),
        notificationType: typeStr,
        isRead: false,
        payload: message.data,
      ),
    );
  }

  /// Show standard local notification
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String channelId = channelSystem,
    String? imageUrl,
  }) async {
    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      'KSCOS Notifications',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      largeIcon: imageUrl != null ? DrawableResourceAndroidBitmap(imageUrl) : null,
      styleInformation: BigTextStyleInformation(body),
      actions: <AndroidNotificationAction>[
        const AndroidNotificationAction('view', 'View Order', showsUserInterface: true),
        const AndroidNotificationAction('dismiss', 'Dismiss', showsUserInterface: false),
      ],
    );

    NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _localPlugin.show(id, title, body, details, payload: payload);
  }

  /// Repeating Notification
  static Future<void> repeatNotification({
    required int id,
    required String title,
    required String body,
    required RepeatInterval interval,
  }) async {
    await _localPlugin.periodicallyShow(
      id,
      title,
      body,
      interval,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          channelSystem,
          'Daily Reminders',
          importance: Importance.defaultImportance,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  /// Scheduled Notification
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    await _localPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          channelSystem,
          'Reminders',
          importance: Importance.high,
        ),
      ),
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  /// Tapping handling
  static void _onNotificationTapped(NotificationResponse response) {
    if (response.payload != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(response.payload!);
        _handleNotificationPayload(data);
      } catch (e) {
        debugPrint("Error parsing notification payload: $e");
      }
    }
  }

  /// Deep Navigation based on payload
  static void _handleNotificationPayload(Map<String, dynamic> data) {
    if (AppRouter.navigatorKey.currentState == null) return;

    String screen = data['screen'] ?? 'home';

    switch (screen) {
      case 'order_tracking':
        // navigatorKey.currentState?.pushNamed('/order_tracking', arguments: id);
        break;
      case 'notification_screen':
        // navigatorKey.currentState?.pushNamed('/notifications');
        break;
      case 'cart':
        // navigatorKey.currentState?.pushNamed('/cart');
        break;
      case 'offers':
        // navigatorKey.currentState?.pushNamed('/offers');
        break;
      default:
        // navigatorKey.currentState?.pushNamed('/home');
        break;
    }
  }

  /// Clear all notifications from system tray and local history
  static Future<void> clearAllNotifications() async {
    try {
      // 1. Clear local notifications (system tray)
      await _localPlugin.cancelAll();

      // 2. Clear from history provider if context is available
      if (AppRouter.navigatorKey.currentContext != null) {
        final provider = Provider.of<NotificationProvider>(
          AppRouter.navigatorKey.currentContext!,
          listen: false,
        );
        await provider.clearAll();
      }

      debugPrint("All notifications cleared");
    } catch (e) {
      debugPrint("Error clearing notifications: $e");
    }
  }

  /// Badge Management
  static Future<void> updateBadgeCount(int count) async {
    // Note: On Android, this usually requires a 3rd party lib or specific OEM support.
    // iOS handles this via DarwinNotificationDetails or specific badge APIs.
  }
}
