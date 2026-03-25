import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

class LocalSettingsRepository implements SettingsRepository {
  static const String _themeModeKey = 'settings.theme_mode';

  @override
  Future<AppSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    final rawValue = preferences.getString(_themeModeKey);
    final themeMode = rawValue == null
        ? ThemeMode.system
        : ThemeMode.values.byName(rawValue);
    return AppSettings(themeMode: themeMode);
  }

  @override
  Future<void> save(AppSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeModeKey, settings.themeMode.name);
  }
}
