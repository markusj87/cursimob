import 'package:flutter/foundation.dart';

/// Application configuration and environment defaults.
abstract final class AppConfig {
  /// API base URL. Uses [API_BASE_URL] dart-define when set, otherwise picks a
  /// sensible dev default (Android emulator → host loopback).
  static String get apiBaseUrl {
    const env = String.fromEnvironment('API_BASE_URL');
    if (env.isNotEmpty) return env;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/v1';
    }
    return 'http://localhost:3000/v1';
  }

  static String get wsBaseUrl {
    const env = String.fromEnvironment('WS_BASE_URL');
    if (env.isNotEmpty) return env;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'ws://10.0.2.2:3000/v1';
    }
    return 'ws://localhost:3000/v1';
  }

  static const accessTokenKey = 'access_token';
  static const refreshTokenKey = 'refresh_token';
  static const themeModeKey = 'pref_theme_mode';
  static const localeKey = 'pref_locale';
}
