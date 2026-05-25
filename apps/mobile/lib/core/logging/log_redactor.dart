/// Strips sensitive fields from structured log payloads.
abstract final class LogRedactor {
  static const _redactPaths = {
    'authorization',
    'Authorization',
    'x-api-key',
    'apiKey',
    'api_key',
    'password',
    'passwordHash',
    'refreshToken',
    'accessToken',
    'cursorApiKey',
  };

  static final _pattern = RegExp(
    r'(Bearer\s+\S+|sk-[a-zA-Z0-9]+|key_[a-zA-Z0-9]+)',
    caseSensitive: false,
  );

  static dynamic redact(dynamic value) {
    if (value == null) return value;
    if (value is String) {
      return value.replaceAll(_pattern, '[REDACTED]');
    }
    if (value is List) {
      return value.map(redact).toList();
    }
    if (value is Map) {
      return value.map((key, val) {
        if (_redactPaths.contains(key.toString())) {
          return MapEntry(key, '[REDACTED]');
        }
        return MapEntry(key, redact(val));
      });
    }
    return value;
  }
}
