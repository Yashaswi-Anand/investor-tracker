import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/error_mapper.dart';
import '../models/config_json_readers.dart';
import 'config_remote_data_source.dart';

/// Fetches the config as a JSON document from a URL.
///
/// The document is a static file on the website, so editing it is a deploy
/// of one file and needs no backend at all.
final class RestConfigDataSource implements ConfigRemoteDataSource {
  RestConfigDataSource(
    this._dio,
    this._url, {
    required this._freshness,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Dio _dio;
  final String _url;
  final Duration _freshness;
  final DateTime Function() _clock;

  @override
  Future<Map<String, dynamic>> fetch() async {
    final Response<String> response;
    try {
      response = await _dio.get<String>(
        _url,
        queryParameters: {'v': _cacheBucket()},
        // Read as text and decode here: some hosts serve .json as
        // text/plain, and Dio would then hand back a String, not a Map.
        options: Options(responseType: ResponseType.plain),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    final body = response.data;
    if (body == null || body.trim().isEmpty) {
      throw const ParseException('The config URL returned an empty body.');
    }
    return decodeConfigJson(body);
  }

  /// A value that changes once per refresh interval.
  ///
  /// The website sits behind a CDN that would otherwise serve a stale copy
  /// for as long as it likes. Changing the query string once per interval
  /// gets a fresh copy exactly as often as the app wants one, while letting
  /// every phone in the same interval share the CDN's cached copy.
  String _cacheBucket() {
    final minutes = _freshness.inMinutes;
    final epochMinutes = _clock().toUtc().millisecondsSinceEpoch ~/ 60000;
    return minutes <= 0 ? '$epochMinutes' : '${epochMinutes ~/ minutes}';
  }
}
