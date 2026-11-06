import 'package:dio/dio.dart';

import '../constants/app_constants.dart';

/// Retries a failed GET when a second attempt could plausibly succeed.
///
/// Only GET: every other method may already have changed something on the
/// server, and repeating it is how a payment goes through twice. Only
/// transient failures — a dropped connection, a timeout, a 5xx. A 4xx is the
/// request's own fault and will fail identically, and a 429 is the server
/// asking to be left alone, which a retry would ignore.
///
/// The delay doubles each time: 400 ms, then 800 ms.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this._dio, {
    this.maxRetries = AppConstants.maxRetries,
    this.baseDelay = AppConstants.retryBaseDelay,
  });

  final Dio _dio;
  final int maxRetries;
  final Duration baseDelay;

  static const String _attemptKey = 'retry.attempt';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (attempt >= maxRetries || !_isRetryable(err)) {
      handler.next(err);
      return;
    }

    await Future<void>.delayed(baseDelay * (1 << attempt));
    options.extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _isRetryable(DioException err) {
    if (err.requestOptions.method.toUpperCase() != 'GET') return false;
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => _isRetryableStatus(
        err.response?.statusCode,
      ),
      _ => false,
    };
  }

  /// 5xx except 501, which means the server will never support the request.
  bool _isRetryableStatus(int? status) =>
      status != null && status >= 500 && status != 501;
}
