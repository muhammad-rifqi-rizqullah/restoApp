import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'data/api_service.dart';
import 'provider/restaurant_list_provider.dart';
import 'provider/restaurant_detail_provider.dart';
import 'provider/restaurant_search_provider.dart';
import 'provider/restaurant_review_provider.dart';
import 'provider/favorite_provider.dart';
import 'provider/theme_provider.dart';
import 'provider/scheduling_provider.dart';
import 'provider/home_index_provider.dart';
import 'utils/notification_helper.dart';
import 'utils/background_service.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final notificationHelper = NotificationHelper();
  await notificationHelper.initNotifications();
  await AndroidAlarmManager.initialize();
  await BackgroundService.initialize();

  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;

  const MyApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => RestaurantListProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => RestaurantDetailProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => RestaurantSearchProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => RestaurantReviewProvider(apiService: apiService),
        ),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs: prefs)),
        ChangeNotifierProvider(create: (_) => SchedulingProvider(prefs: prefs)),
        ChangeNotifierProvider(create: (_) => HomeIndexProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Restaurant App',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
