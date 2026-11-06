import 'app_exception.dart';

/// Why an operation did not succeed, as the layers above data see it.
///
/// Sealed so presentation can `switch` over every case and the compiler
/// says when a new one is added and not handled.
sealed class Failure {
  const Failure(this.message);

  /// For logs only; widgets map the failure type to localised text.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;
}

final class ParseFailure extends Failure {
  const ParseFailure(super.message);
}

final class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Anything not anticipated. Logged, shown generically.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}

/// The failure for an error caught in a repository.
Failure failureFromError(Object error) => switch (error) {
  NetworkException(:final message) => NetworkFailure(message),
  ServerException(:final message, :final statusCode) => ServerFailure(
    message,
    statusCode: statusCode,
  ),
  ParseException(:final message) => ParseFailure(message),
  CacheException(:final message) => CacheFailure(message),
  _ => UnexpectedFailure(error.toString()),
};
