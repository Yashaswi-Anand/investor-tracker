/// Errors thrown inside the data layer.
///
/// Data sources throw these; repositories catch them and return a
/// `Failure` inside a `Result`. Nothing above the data layer ever sees an
/// exception, so a widget can never be the one that forgot to catch.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// For logs. User-facing wording comes from the failure type, localised.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The server could not be reached: offline, timed out, DNS, TLS.
final class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// The server answered, but not with success.
final class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});

  final int? statusCode;
}

/// The response arrived but could not be understood.
final class ParseException extends AppException {
  const ParseException(super.message);
}

/// Local storage could not be read or written.
final class CacheException extends AppException {
  const CacheException(super.message);
}
