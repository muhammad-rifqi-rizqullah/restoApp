import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  static NotificationHelper? _instance;
  FlutterLocalNotificationsPlugin? _flutterLocalNotificationsPlugin;

  NotificationHelper._internal();

  factory NotificationHelper() {
    _instance ??= NotificationHelper._internal();
    return _instance!;
  }

  Future<void> initNotifications() async {
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await _flutterLocalNotificationsPlugin!.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {},
    );
  }

  Future<void> showNotification({
    required String title,
    required String body,
    required String payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'restaurant_reminder_channel',
      'Restaurant Reminder',
      channelDescription: 'Daily restaurant recommendation reminder',
      importance: Importance.high,
      priority: Priority.high,
      ticker: 'Restaurant Reminder',
    );
    const notificationDetails = NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin?.show(
      0,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }
}
