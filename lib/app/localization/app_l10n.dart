import 'package:flutter/material.dart';

extension AppL10n on BuildContext {
  bool get isChinese {
    final languageCode = Localizations.localeOf(this).languageCode.toLowerCase();
    return languageCode.startsWith('zh');
  }

  String tr({
    required String en,
    required String zh,
  }) {
    return isChinese ? zh : en;
  }
}
