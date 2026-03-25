import 'package:flutter/foundation.dart';

class AppLogger {
  const AppLogger();

  void info(String message) {
    debugPrint('[INFO] $message');
  }

  void error(String message, [Object? error]) {
    debugPrint('[ERROR] $message ${error ?? ''}'.trim());
  }
}
