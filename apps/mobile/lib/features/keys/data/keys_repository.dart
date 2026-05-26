import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/core/result/result.dart';

class CursorKeyStatus {
  const CursorKeyStatus({
    required this.maskedSuffix,
    required this.valid,
    this.validatedAt,
  });

  factory CursorKeyStatus.fromJson(Map<String, dynamic> json) {
    return CursorKeyStatus(
      maskedSuffix: json['maskedSuffix'] as String,
      valid: json['valid'] as bool,
      validatedAt: json['validatedAt'] != null
          ? DateTime.tryParse(json['validatedAt'] as String)
          : null,
    );
  }

  final String maskedSuffix;
  final bool valid;
  final DateTime? validatedAt;
}

class KeysRepository {
  KeysRepository({required DioClient client}) : _client = client;

  final DioClient _client;

  Future<Result<CursorKeyStatus>> getStatus() async {
    try {
      final status = await _client.getJson(
        '/me/cursor-key',
        parser: CursorKeyStatus.fromJson,
      );
      return ok(status);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<CursorKeyStatus>> saveKey(String cursorApiKey) async {
    try {
      final status = await _client.putJson(
        '/me/cursor-key',
        data: {'cursorApiKey': cursorApiKey},
        parser: CursorKeyStatus.fromJson,
      );
      return ok(status);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<void>> deleteKey() async {
    try {
      await _client.deleteEmpty('/me/cursor-key');
      return ok(null);
    } on AppError catch (e) {
      return err(e);
    }
  }
}
