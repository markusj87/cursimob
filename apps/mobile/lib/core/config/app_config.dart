import 'package:flutter/foundation.dart';

/// Application configuration and environment defaults.
abstract final class AppConfig {
  /// API base URL. Uses [API_BASE_URL] dart-define when set, otherwise picks a
  /// sensible dev default (Android emulator → host loopback).
  static String get apiBaseUrl {
    const env = String.fromEnvironment('API_BASE_URL');
    final url = env.isNotEmpty ? env : _devApiBaseUrl;
    _enforceSecureTransport(url, isWebSocket: false);
    return url;
  }

  static String get wsBaseUrl {
    const env = String.fromEnvironment('WS_BASE_URL');
    final url = env.isNotEmpty ? env : _devWsBaseUrl;
    _enforceSecureTransport(url, isWebSocket: true);
    return url;
  }

  static const accessTokenKey = 'access_token';
  static const refreshTokenKey = 'refresh_token';
  static const themeModeKey = 'pref_theme_mode';
  static const localeKey = 'pref_locale';
  static const allowInsecureTransport = bool.fromEnvironment(
    'ALLOW_INSECURE_TRANSPORT',
  );

  static String get _devApiBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/v1';
    }
    return 'http://localhost:3000/v1';
  }

  static String get _devWsBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'ws://10.0.2.2:3000/v1';
    }
    return 'ws://localhost:3000/v1';
  }

  static void _enforceSecureTransport(String url, {required bool isWebSocket}) {
    if (!kReleaseMode || allowInsecureTransport) {
      return;
    }
    final scheme = Uri.parse(url).scheme;
    if (isWebSocket) {
      if (scheme != 'wss') {
        throw StateError(
          'WS_BASE_URL must use wss:// in release builds. '
          'Pass --dart-define=WS_BASE_URL=wss://your-api.example/v1',
        );
      }
      return;
    }
    if (scheme != 'https') {
      throw StateError(
        'API_BASE_URL must use https:// in release builds. '
        'Pass --dart-define=API_BASE_URL=https://your-api.example/v1',
      );
    }
  }
}
