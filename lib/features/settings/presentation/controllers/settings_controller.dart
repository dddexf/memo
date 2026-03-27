import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/infrastructure_providers.dart';
import '../../domain/app_settings.dart';

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() {
    return ref.watch(settingsRepositoryProvider).load();
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    final current = state.valueOrNull ??
        const AppSettings(
          themeMode: ThemeMode.system,
          appLanguage: AppLanguage.english,
        );
    final updated = current.copyWith(themeMode: themeMode);
    state = AsyncData(updated);
    await ref.read(settingsRepositoryProvider).save(updated);
  }

  Future<void> setAppLanguage(AppLanguage appLanguage) async {
    final current = state.valueOrNull ??
        const AppSettings(
          themeMode: ThemeMode.system,
          appLanguage: AppLanguage.english,
        );
    final updated = current.copyWith(appLanguage: appLanguage);
    state = AsyncData(updated);
    await ref.read(settingsRepositoryProvider).save(updated);
  }
}
