import 'package:cursimob/core/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists local UI preferences (theme mode, locale) so the user sees the
/// same look on next launch even before any backend profile is loaded.
class SettingsStorage {
  SettingsStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  Future<ThemeMode?> readThemeMode() async {
    final value = await _storage.read(key: AppConfig.themeModeKey);
    return _decodeThemeMode(value);
  }

  Future<void> writeThemeMode(ThemeMode mode) {
    return _storage.write(
      key: AppConfig.themeModeKey,
      value: _encodeThemeMode(mode),
    );
  }

  Future<Locale?> readLocale() async {
    final value = await _storage.read(key: AppConfig.localeKey);
    if (value == null || value.isEmpty) return null;
    return Locale(value);
  }

  Future<void> writeLocale(Locale? locale) {
    if (locale == null) {
      return _storage.delete(key: AppConfig.localeKey);
    }
    return _storage.write(
      key: AppConfig.localeKey,
      value: locale.languageCode,
    );
  }

  String _encodeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  ThemeMode? _decodeThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return null;
    }
  }
}
