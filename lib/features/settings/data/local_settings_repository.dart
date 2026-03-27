import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

class LocalSettingsRepository implements SettingsRepository {
  static const String _themeModeKey = 'settings.theme_mode';
  static const String _appLanguageKey = 'settings.app_language';

  @override
  Future<AppSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    final rawThemeMode = preferences.getString(_themeModeKey);
    final themeMode = rawThemeMode == null
        ? ThemeMode.system
        : ThemeMode.values.byName(rawThemeMode);
    final appLanguage = AppLanguage.fromCode(
      preferences.getString(_appLanguageKey),
    );

    return AppSettings(
      themeMode: themeMode,
      appLanguage: appLanguage,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeModeKey, settings.themeMode.name);
    await preferences.setString(_appLanguageKey, settings.appLanguage.code);
  }
}
