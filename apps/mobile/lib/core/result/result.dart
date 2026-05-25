import 'package:cursimob/core/result/app_error.dart';

/// Discriminated result for service-layer operations.
sealed class Result<T> {
  const Result();

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;

  T? get valueOrNull => switch (this) {
        Ok(value: final v) => v,
        Err() => null,
      };

  AppError? get errorOrNull => switch (this) {
        Ok() => null,
        Err(error: final e) => e,
      };

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Ok(value: final v) => Ok(transform(v)),
        Err(error: final e) => Err(e),
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.error);
  final AppError error;
}

Result<T> ok<T>(T value) => Ok(value);
Result<T> err<T>(AppError error) => Err(error);
