import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/domain/app_settings.dart';
import '../features/settings/presentation/controllers/settings_controller.dart';
import '../shared/presentation/widgets/error_state_card.dart';
import 'localization/app_l10n.dart';
import 'providers/infrastructure_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class MemoApp extends ConsumerWidget {
  const MemoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final startup = ref.watch(appStartupProvider);
    final themeMode = settings.valueOrNull?.themeMode ?? ThemeMode.system;
    final appLanguage =
        settings.valueOrNull?.appLanguage ?? AppLanguage.english;

    return MaterialApp.router(
      title: 'Memo App',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: appLanguage.locale,
      supportedLocales: AppLanguage.values
          .map((language) => language.locale)
          .toList(growable: false),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: AppRouter.router,
      builder: (context, child) {
        return startup.when(
          data: (_) => child ?? const SizedBox.shrink(),
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => Scaffold(
            body: Center(
              child: ErrorStateCard(
                title: context.tr(en: 'Startup failed', zh: '启动失败'),
                message: error.toString(),
                onRetry: () => ref.invalidate(appStartupProvider),
              ),
            ),
          ),
        );
      },
    );
  }
}
