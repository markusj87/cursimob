/// Application configuration and environment defaults.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/v1',
  );

  static const wsBaseUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'ws://localhost:3000/v1',
  );

  static const accessTokenKey = 'access_token';
  static const refreshTokenKey = 'refresh_token';
  static const themeModeKey = 'pref_theme_mode';
  static const localeKey = 'pref_locale';
}
