import '../errors/failure.dart';

/// The outcome of an operation that can fail: a value, or a [Failure].
///
/// A sealed class rather than a package's `Either`, because Dart 3's
/// exhaustive `switch` already gives everything `Either` was for:
///
/// ```dart
/// switch (await repository.refresh()) {
///   case Ok(:final value): show(value);
///   case Err(:final failure): report(failure);
/// }
/// ```
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;

  /// The value, or null on failure.
  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Err() => null,
  };

  /// Collapses both cases into one value.
  R fold<R>({
    required R Function(Failure failure) onErr,
    required R Function(T value) onOk,
  }) => switch (this) {
    Ok(:final value) => onOk(value),
    Err(:final failure) => onErr(failure),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}

/// Runs [body] and turns anything it throws into an [Err], so repositories
/// cannot leak an exception by forgetting a catch.
Future<Result<T>> guard<T>(Future<T> Function() body) async {
  try {
    return Ok(await body());
  } on Object catch (error) {
    return Err(failureFromError(error));
  }
}
