import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import '../utils/background_service.dart';

class SchedulingProvider extends ChangeNotifier {
  static const String _key = 'isDailyReminderActive';
  final SharedPreferences _prefs;
  late bool _isDailyReminderActive;

  SchedulingProvider({required SharedPreferences prefs}) : _prefs = prefs {
    _isDailyReminderActive = _prefs.getBool(_key) ?? false;
  }

  bool get isDailyReminderActive => _isDailyReminderActive;

  Future<void> enableDailyReminder(bool value) async {
    _isDailyReminderActive = value;
    await _prefs.setBool(_key, value);

    if (value) {
      await _scheduleDailyReminder();
    } else {
      await AndroidAlarmManager.cancel(BackgroundService.alarmId);
    }

    notifyListeners();
  }

  Future<void> _scheduleDailyReminder() async {
    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, 11, 0);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await AndroidAlarmManager.periodic(
      const Duration(hours: 24),
      BackgroundService.alarmId,
      callback,
      startAt: scheduledTime,
      exact: true,
      wakeup: true,
    );
  }
}
