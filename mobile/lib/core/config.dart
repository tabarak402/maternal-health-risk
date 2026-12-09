import 'package:flutter/foundation.dart';

/// Base URL of the FastAPI backend.
///
/// Override at build time:
///   flutter run --dart-define=API_URL=http://192.168.1.20:8000
/// Defaults: the Android emulator reaches the host machine at 10.0.2.2,
/// everything else (web, iOS simulator, desktop) at localhost.
class AppConfig {
  static const _fromEnv = String.fromEnvironment('API_URL');

  static String get apiBaseUrl {
    final root = _fromEnv.isNotEmpty
        ? _fromEnv
        : (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
        ? 'http://10.0.2.2:8000'
        : 'http://localhost:8000';
    return '$root/api/v1';
  }
}
