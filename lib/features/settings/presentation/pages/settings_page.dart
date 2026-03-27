import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_l10n.dart';
import '../../domain/app_settings.dart';
import '../../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../../shared/presentation/widgets/error_state_card.dart';
import '../controllers/settings_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);

    return AppShellScaffold(
      title: context.tr(en: 'Settings', zh: '设置'),
      selectedIndex: 2,
      body: settings.when(
        data: (data) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        context.tr(en: 'Theme mode', zh: '主题模式'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: <ButtonSegment<ThemeMode>>[
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            label: Text(context.tr(en: 'System', zh: '跟随系统')),
                            icon: const Icon(Icons.phone_android_outlined),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            label: Text(context.tr(en: 'Light', zh: '浅色')),
                            icon: const Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            label: Text(context.tr(en: 'Dark', zh: '深色')),
                            icon: const Icon(Icons.dark_mode_outlined),
                          ),
                        ],
                        selected: <ThemeMode>{data.themeMode},
                        onSelectionChanged: (selection) {
                          ref
                              .read(settingsControllerProvider.notifier)
                              .setThemeMode(selection.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        context.tr(en: 'Language', zh: '语言'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<AppLanguage>(
                        segments: <ButtonSegment<AppLanguage>>[
                          ButtonSegment<AppLanguage>(
                            value: AppLanguage.english,
                            label: Text(context.tr(en: 'English', zh: '英文')),
                            icon: const Icon(Icons.language),
                          ),
                          ButtonSegment<AppLanguage>(
                            value: AppLanguage.chinese,
                            label: Text(context.tr(en: 'Chinese', zh: '中文')),
                            icon: const Icon(Icons.translate),
                          ),
                        ],
                        selected: <AppLanguage>{data.appLanguage},
                        onSelectionChanged: (selection) {
                          ref
                              .read(settingsControllerProvider.notifier)
                              .setAppLanguage(selection.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => ErrorStateCard(
          title: context.tr(en: 'Settings unavailable', zh: '设置暂不可用'),
          message: error.toString(),
          onRetry: () => ref.invalidate(settingsControllerProvider),
        ),
      ),
    );
  }
}
