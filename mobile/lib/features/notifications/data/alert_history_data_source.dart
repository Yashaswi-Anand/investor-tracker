import 'package:dio/dio.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/error_mapper.dart';
import '../domain/sent_alert.dart';

/// The latest sent alerts, newest first.
///
/// Row-level security lets the anon key read only events whose status is
/// 'sent' (database/migrations/2026-12-09_ipo_notifications.sql). The
/// scheduler deletes old rows; see Store.prune_history in scraper/.
class AlertHistoryDataSource {
  const AlertHistoryDataSource(this._dio);

  final Dio _dio;

  Future<List<SentAlert>> fetchRecent({
    int limit = SentAlert.historySize,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(
        '/rest/v1/notification_events',
        queryParameters: {
          'select': 'event_key,type,title,body,url,sent_at',
          'status': 'eq.sent',
          'order': 'sent_at.desc.nullslast',
          'limit': '$limit',
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    final body = response.data;
    if (body is! List<Object?>) {
      throw const ParseException('Expected a list of rows.');
    }
    return [
      for (final row in body)
        if (row is Map<String, dynamic>) ?SentAlert.fromRow(row),
    ];
  }
}
