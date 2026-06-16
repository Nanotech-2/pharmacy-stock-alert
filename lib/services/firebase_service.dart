// Removed unused import.

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:pharmacy_stock_alert/services/notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Runs in background isolate. Initialize needed services here.
  await Firebase.initializeApp();
  await NotificationService.instance.init();

  final data = message.data;
  final title =
      message.notification?.title ?? data['title'] ?? 'PharmaStock Alert';
  final body = message.notification?.body ?? data['body'] ?? '';

  await NotificationService.instance.showAlert(title: title, body: body);
}

class FirebaseService {
  FirebaseService._internal();
  static final FirebaseService instance = FirebaseService._internal();

  final FirebaseMessaging _fm = FirebaseMessaging.instance;

  Future<void> init() async {
    await Firebase.initializeApp();

    // iOS / macOS permission request
    NotificationSettings settings = await _fm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (kDebugMode) {
      debugPrint('FCM permission status: ${settings.authorizationStatus}');
    }

    // Foreground message handling
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final title = message.notification?.title ??
          message.data['title'] ??
          'PharmaStock Alert';
      final body = message.notification?.body ?? message.data['body'] ?? '';
      await NotificationService.instance.showAlert(title: title, body: body);
    });

    // When app opened from a terminated state via a message
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null && kDebugMode) {
        debugPrint('App opened from terminated message: ${message.messageId}');
      }
    });

    // When app is opened from background via notification tap
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      if (kDebugMode) debugPrint('Message clicked!: ${message.messageId}');
    });

    // Get and persist token
    final token = await _fm.getToken();
    if (kDebugMode) debugPrint('FCM token: $token');
    await _saveToken(token);

    // Token refresh listener
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      if (kDebugMode) debugPrint('FCM token refreshed: $newToken');
      await _saveToken(newToken);
    });
  }

  Future<void> _saveToken(String? token) async {
    if (token == null) return;
    try {
      final box = await Hive.openBox('app_settings');
      await box.put('fcm_token', token);
    } catch (e) {
      if (kDebugMode) print('Failed saving token to Hive: $e');
    }
  }

  Future<String?> getSavedToken() async {
    try {
      final box = await Hive.openBox('app_settings');
      return box.get('fcm_token') as String?;
    } catch (_) {
      return null;
    }
  }
}
