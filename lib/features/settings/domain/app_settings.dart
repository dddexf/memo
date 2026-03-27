import 'package:flutter/material.dart';

enum AppLanguage {
  english('en', Locale('en')),
  chinese('zh', Locale('zh'));

  const AppLanguage(this.code, this.locale);

  final String code;
  final Locale locale;

  static AppLanguage fromCode(String? code) {
    for (final language in AppLanguage.values) {
      if (language.code == code) {
        return language;
      }
    }
    return AppLanguage.english;
  }
}

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.appLanguage,
  });

  final ThemeMode themeMode;
  final AppLanguage appLanguage;

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppLanguage? appLanguage,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      appLanguage: appLanguage ?? this.appLanguage,
    );
  }
}
