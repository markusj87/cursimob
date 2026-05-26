import 'package:cursimob/core/config/app_config.dart';
import 'package:cursimob/core/network/auth_interceptor.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Configured Dio client for the cursimob API.
class DioClient {
  DioClient({
    required TokenStorage tokenStorage,
    void Function()? onUnauthorized,
  }) : _dio = _createDio(tokenStorage, onUnauthorized);

  final Dio _dio;

  Dio get dio => _dio;

  static Dio _createDio(
    TokenStorage tokenStorage,
    void Function()? onUnauthorized,
  ) {
    final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(
      AuthInterceptor(
        tokenStorage: tokenStorage,
        refreshDio: refreshDio,
        onUnauthorized: onUnauthorized,
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(LoggingInterceptor());
    }
    return dio;
  }

  Future<T> getJson<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Map<String, dynamic> json) parser,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query,
      );
      return parser(response.data ?? {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<T> postJson<T>(
    String path, {
    Object? data,
    Map<String, String>? headers,
    required T Function(Map<String, dynamic> json) parser,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        path,
        data: data ?? const <String, dynamic>{},
        options: Options(headers: headers),
      );
      return parser(response.data ?? {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<T> putJson<T>(
    String path, {
    Object? data,
    required T Function(Map<String, dynamic> json) parser,
  }) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        path,
        data: data,
      );
      return parser(response.data ?? {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<T> patchJson<T>(
    String path, {
    Object? data,
    required T Function(Map<String, dynamic> json) parser,
  }) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        path,
        data: data,
      );
      return parser(response.data ?? {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> postEmpty(String path, {Object? data}) async {
    try {
      await _dio.post<void>(path, data: data ?? const <String, dynamic>{});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> deleteEmpty(String path, {Object? data}) async {
    try {
      await _dio.delete<void>(path, data: data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppError _mapError(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return AppError.network();
    }
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      return AppError.fromJson(data);
    }
    return AppError(
      code: 'http_${e.response?.statusCode ?? 0}',
      message: e.message ?? 'Request failed',
      retryable: (e.response?.statusCode ?? 0) >= 500,
    );
  }
}
