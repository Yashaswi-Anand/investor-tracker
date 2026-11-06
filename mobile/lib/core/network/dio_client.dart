import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../config/env.dart';
import '../constants/app_constants.dart';
import 'retry_interceptor.dart';

/// A Dio instance with this app's timeouts, retries and (optionally) logs.
///
/// One per backend rather than one shared, so each keeps its own base URL
/// and headers — the database key must never ride along to a config CDN.
Dio buildDio({
  String baseUrl = '',
  Map<String, String> headers = const {},
  bool logs = Env.httpLogs,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      headers: headers,
    ),
  );
  dio.interceptors.add(RetryInterceptor(dio));
  if (logs) {
    dio.interceptors.add(
      LogInterceptor(
        // Headers carry the API key and bodies can be large; the line that
        // matters for debugging is the URL and status.
        requestHeader: false,
        responseHeader: false,
        logPrint: (line) => debugPrint(line.toString()),
      ),
    );
  }
  return dio;
}
