/// Structured application error aligned with API responses.
class AppError implements Exception {
  const AppError({
    required this.code,
    required this.message,
    required this.retryable,
    this.details,
  });

  factory AppError.fromJson(Map<String, dynamic> json) {
    return AppError(
      code: json['code'] as String? ?? 'internal_error',
      message: json['message'] as String? ?? 'Unknown error',
      retryable: json['retryable'] as bool? ?? false,
      details: json['details'] as Map<String, dynamic>?,
    );
  }

  factory AppError.network([String? message]) => AppError(
        code: 'network_error',
        message: message ?? 'Network error',
        retryable: true,
      );

  factory AppError.unauthorized([String? message]) => AppError(
        code: 'unauthorized',
        message: message ?? 'Unauthorized',
        retryable: false,
      );

  final String code;
  final String message;
  final bool retryable;
  final Map<String, dynamic>? details;

  @override
  String toString() => 'AppError($code): $message';
}
