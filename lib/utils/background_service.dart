import 'dart:math';
import 'dart:isolate';
import 'dart:ui';
import '../data/api_service.dart';
import 'notification_helper.dart';

class BackgroundService {
  static const int alarmId = 1;
  static const String isolateName = 'restaurantAlarmIsolate';
  static SendPort? uiSendPort;
  static ReceivePort? _port;

  static Future<void> initialize() async {
    _port = ReceivePort();
    IsolateNameServer.registerPortWithName(_port!.sendPort, isolateName);
  }
}

@pragma('vm:entry-point')
Future<void> callback() async {
  final notificationHelper = NotificationHelper();
  await notificationHelper.initNotifications();

  try {
    final apiService = ApiService();
    final restaurants = await apiService.getRestaurantList();
    if (restaurants.isNotEmpty) {
      final random = Random();
      final restaurant = restaurants[random.nextInt(restaurants.length)];
      await notificationHelper.showNotification(
        title: 'Rekomendasi Restoran 🍽️',
        body:
            '${restaurant.name} di ${restaurant.city} — ⭐ ${restaurant.rating}',
        payload: restaurant.id,
      );
    }
  } catch (_) {
    await notificationHelper.showNotification(
      title: 'Waktunya Makan Siang! 🍽️',
      body: 'Yuk cek restoran rekomendasi hari ini!',
      payload: '',
    );
  }

  BackgroundService.uiSendPort ??= IsolateNameServer.lookupPortByName(
    BackgroundService.isolateName,
  );
  BackgroundService.uiSendPort?.send(null);
}
