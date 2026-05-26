import 'package:cursimob/core/config/app_config.dart';
import 'package:cursimob/core/logging/log_redactor.dart';
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:dio/dio.dart';

/// Attaches bearer tokens and refreshes on 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required Dio refreshDio,
    void Function()? onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _refreshDio = refreshDio,
        _onUnauthorized = onUnauthorized;

  final TokenStorage _tokenStorage;
  final Dio _refreshDio;
  final void Function()? _onUnauthorized;
  Future<void>? _refreshInFlight;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    final refresh = await _tokenStorage.readRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      _onUnauthorized?.call();
      handler.next(err);
      return;
    }

    try {
      await _refreshTokens(refresh);
      final retry = await _retry(err.requestOptions);
      handler.resolve(retry);
    } on DioException catch (retryErr) {
      _onUnauthorized?.call();
      handler.next(retryErr);
    }
  }

  Future<void> _refreshTokens(String refresh) async {
    if (_refreshInFlight != null) {
      await _refreshInFlight;
      return;
    }

    final refreshFuture = _performRefresh(refresh);
    _refreshInFlight = refreshFuture;
    try {
      await refreshFuture;
    } finally {
      if (identical(_refreshInFlight, refreshFuture)) {
        _refreshInFlight = null;
      }
    }
  }

  Future<void> _performRefresh(String refresh) async {
    final response = await _refreshDio.post<Map<String, dynamic>>(
      '${AppConfig.apiBaseUrl}/auth/refresh',
      data: {'refreshToken': refresh},
    );
    final data = response.data!;
    await _tokenStorage.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
  }

  Future<Response<dynamic>> _retry(RequestOptions options) async {
    final dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
    final token = await _tokenStorage.readAccessToken();
    final headers = Map<String, dynamic>.from(options.headers);
    headers['Authorization'] = 'Bearer $token';
    return dio.request(
      options.path,
      data: options.data,
      queryParameters: options.queryParameters,
      options: Options(
        method: options.method,
        headers: headers,
        contentType: options.contentType,
        responseType: options.responseType,
      ),
    );
  }
}

/// Logs requests with redacted sensitive fields.
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: avoid_print
    print('[HTTP] ${options.method} ${options.uri}');
    if (options.data != null) {
      // ignore: avoid_print
      print('[HTTP body] ${LogRedactor.redact(options.data)}');
    }
    handler.next(options);
  }
}
