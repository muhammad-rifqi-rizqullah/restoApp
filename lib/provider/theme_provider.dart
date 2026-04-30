import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _key = 'isDarkMode';
  final SharedPreferences _prefs;
  late bool _isDarkMode;

  ThemeProvider({required SharedPreferences prefs}) : _prefs = prefs {
    _isDarkMode = _prefs.getBool(_key) ?? false;
  }

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _prefs.setBool(_key, _isDarkMode);
    notifyListeners();
  }
}
