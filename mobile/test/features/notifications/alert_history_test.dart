import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/notifications/data/alert_history_data_source.dart';
import 'package:investor/features/notifications/domain/notification_settings.dart';
import 'package:investor/features/notifications/domain/sent_alert.dart';

/// Answers every request with [rows] and remembers the query it was given.
Dio _fakeSupabase(List<Object?> rows, List<RequestOptions> seen) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.supabase.co'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        seen.add(options);
        handler.resolve(
          Response<Object?>(
            requestOptions: options,
            data: rows,
            statusCode: 200,
          ),
        );
      },
    ),
  );
  return dio;
}

void main() {
  test('asks for the 15 newest sent alerts only', () async {
    final seen = <RequestOptions>[];
    await AlertHistoryDataSource(_fakeSupabase(const [], seen)).fetchRecent();
    final query = seen.single.queryParameters;
    expect(seen.single.path, '/rest/v1/notification_events');
    expect(query['limit'], '15');
    expect(query['status'], 'eq.sent');
    expect(query['order'], 'sent_at.desc.nullslast');
    expect(SentAlert.historySize, 15);
  });

  test('parses rows and skips broken ones', () async {
    final alerts = await AlertHistoryDataSource(
      _fakeSupabase(const [
        {
          'event_key': 'a:listing:2026-12-10',
          'type': 'listing',
          'title': 'A lists today',
          'body': 'Shares start trading today.',
          'url': '/ipo/a',
          'sent_at': '2026-12-10T04:55:00+00:00',
        },
        {'event_key': 'b:new_ipo', 'type': 'something_new', 'title': 'B'},
        {'title': 'no key'},
        'not a row',
      ], []),
    ).fetchRecent();
    expect(alerts.map((a) => a.key), ['a:listing:2026-12-10', 'b:new_ipo']);
    expect(alerts.first.type, NotificationType.listing);
    expect(alerts.first.sentAt, DateTime.utc(2026, 12, 10, 4, 55));
    expect(alerts.last.type, isNull);
    expect(alerts.last.url, '/');
    expect(alerts.last.sentAt, isNull);
  });
}
