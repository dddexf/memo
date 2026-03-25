import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/presentation/controllers/settings_controller.dart';
import '../shared/presentation/widgets/error_state_card.dart';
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

    return MaterialApp.router(
      title: 'Memo App',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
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
                title: 'Startup failed',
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
