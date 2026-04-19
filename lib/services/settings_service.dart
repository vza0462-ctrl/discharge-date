import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  const SettingsService._();

  static const String _themeModeKey = 'settings_theme_mode';
  static const String _notificationsEnabledKey =
      'settings_notifications_enabled';

  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier<ThemeMode>(
    ThemeMode.dark,
  );
  static final ValueNotifier<bool> notificationsEnabled = ValueNotifier<bool>(
    false,
  );

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    themeMode.value = _themeModeFromString(prefs.getString(_themeModeKey));
    notificationsEnabled.value =
        prefs.getBool(_notificationsEnabledKey) ?? false;
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, _themeModeToString(mode));
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    notificationsEnabled.value = enabled;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);
  }

  static ThemeMode _themeModeFromString(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.dark,
    };
  }

  static String _themeModeToString(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'dark',
    };
  }
}
