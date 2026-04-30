import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../provider/theme_provider.dart';
import '../provider/scheduling_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _handleReminderToggle(
    BuildContext context,
    SchedulingProvider provider,
    bool value,
  ) async {
    if (value && Platform.isAndroid) {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        final result = await Permission.notification.request();
        if (!result.isGranted) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Izin notifikasi diperlukan untuk daily reminder.',
                ),
              ),
            );
          }
          return;
        }
      }
    }
    await provider.enableDailyReminder(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Tampilan',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        Consumer<ThemeProvider>(
          builder: (context, themeProvider, _) {
            return SwitchListTile(
              title: const Text('Tema Gelap'),
              subtitle: const Text('Aktifkan mode gelap pada aplikasi'),
              secondary: Icon(
                themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: theme.colorScheme.primary,
              ),
              value: themeProvider.isDarkMode,
              onChanged: (_) => themeProvider.toggleTheme(),
            );
          },
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Notifikasi',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        Consumer<SchedulingProvider>(
          builder: (context, schedulingProvider, _) {
            return SwitchListTile(
              title: const Text('Daily Reminder'),
              subtitle: const Text('Pengingat makan siang setiap pukul 11.00'),
              secondary: Icon(
                Icons.notifications_active,
                color: theme.colorScheme.primary,
              ),
              value: schedulingProvider.isDailyReminderActive,
              onChanged: (value) =>
                  _handleReminderToggle(context, schedulingProvider, value),
            );
          },
        ),
      ],
    );
  }
}
