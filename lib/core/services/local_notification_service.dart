import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // Initialization settings for Web (mostly does nothing but required for the plugin)
    // Wait, flutter_local_notifications doesn't need InitializationSettingsWeb? Wait, it doesn't exist.
    // It's handled internally for web.
        
    // For Android (if it's added later)
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // For iOS (if it's added later)
    const iosInit = DarwinInitializationSettings();

    const initializationSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
      macOS: iosInit,
    );

    // Initialize the plugin
    // On web, it uses the browser's Notification API.
    await _notificationsPlugin.initialize(settings: initializationSettings);
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'optimiza_notifications',
      'Optimiza Notifications',
      channelDescription: 'Notifications for Optimiza Dashboard',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }
}
