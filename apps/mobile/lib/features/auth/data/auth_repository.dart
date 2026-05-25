import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/core/result/result.dart';
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/features/auth/domain/auth_models.dart';

class AuthRepository {
  AuthRepository({
    required DioClient client,
    required TokenStorage tokenStorage,
  })  : _client = client,
        _tokenStorage = tokenStorage;

  final DioClient _client;
  final TokenStorage _tokenStorage;

  Future<Result<AuthTokens>> register({
    required String email,
    required String password,
    String locale = 'en',
  }) async {
    try {
      final tokens = await _client.postJson(
        '/auth/register',
        data: {'email': email, 'password': password, 'locale': locale},
        parser: AuthTokens.fromJson,
      );
      await _persist(tokens);
      return ok(tokens);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<AuthTokens>> login({
    required String email,
    required String password,
  }) async {
    try {
      final tokens = await _client.postJson(
        '/auth/login',
        data: {'email': email, 'password': password},
        parser: AuthTokens.fromJson,
      );
      await _persist(tokens);
      return ok(tokens);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<UserProfile>> me() async {
    try {
      final profile = await _client.getJson(
        '/me',
        parser: UserProfile.fromJson,
      );
      return ok(profile);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<UserProfile>> patchMe(Map<String, dynamic> body) async {
    try {
      final profile = await _client.patchJson(
        '/me',
        data: body,
        parser: UserProfile.fromJson,
      );
      return ok(profile);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<void> logout() async {
    try {
      await _client.postEmpty('/auth/logout');
    } on AppError {
      // Best-effort logout.
    } finally {
      await _tokenStorage.clear();
    }
  }

  Future<bool> hasSession() async {
    final token = await _tokenStorage.readAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<Result<void>> refreshSession() async {
    final refresh = await _tokenStorage.readRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      return err(
        const AppError(
          code: 'unauthorized',
          message: 'Session expired',
          retryable: false,
        ),
      );
    }
    try {
      final tokens = await _client.postJson(
        '/auth/refresh',
        data: {'refreshToken': refresh},
        parser: AuthTokens.fromJson,
      );
      await _persist(tokens);
      return ok(null);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<void>> deleteAccount({required String password}) async {
    try {
      await _client.deleteEmpty('/me', data: {'password': password});
      await _tokenStorage.clear();
      return ok(null);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<void> _persist(AuthTokens tokens) {
    return _tokenStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
  }
}
