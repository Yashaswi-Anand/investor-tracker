import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Turns a Dio error into the data layer's own exception type, so nothing
/// above a data source needs to know Dio exists.
AppException mapDioException(DioException error) => switch (error.type) {
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout ||
  DioExceptionType.connectionError => NetworkException(
    'Could not reach ${error.requestOptions.uri.host}.',
  ),
  DioExceptionType.badCertificate => NetworkException(
    'The certificate for ${error.requestOptions.uri.host} was not trusted.',
  ),
  DioExceptionType.badResponse => ServerException(
    'HTTP ${error.response?.statusCode} from ${error.requestOptions.uri}.',
    statusCode: error.response?.statusCode,
  ),
  // A response that arrived but could not be decoded in time.
  DioExceptionType.transformTimeout => ParseException(
    'Decoding the response from ${error.requestOptions.uri.host} timed out.',
  ),
  DioExceptionType.cancel => const NetworkException(
    'The request was cancelled.',
  ),
  DioExceptionType.unknown => NetworkException(
    error.message ?? 'The request to ${error.requestOptions.uri.host} failed.',
  ),
};
