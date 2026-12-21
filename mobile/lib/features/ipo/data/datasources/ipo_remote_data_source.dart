import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/error_mapper.dart';

/// Reads the public IPO tables through Supabase's REST API (PostgREST).
///
/// The anon key only has SELECT, enforced by row-level security in
/// database/schema.sql — the same key the website ships to every browser.
class IpoRemoteDataSource {
  const IpoRemoteDataSource(this._dio);

  final Dio _dio;

  /// Everything the list needs, without `details` and `manual`: those hold
  /// demand curves and prose that would multiply the payload for no row.
  static const String listColumns =
      'slug,name,short_name,board,status,symbol,price_band_low,'
      'price_band_high,lot_size,min_investment,issue_size,issue_size_shares,'
      'face_value,gmp,gmp_updated_at,open_date,close_date,allotment_date,'
      'refund_date,demat_date,listing_date,registrar,registrar_url,'
      'subscription_qib,subscription_nii,subscription_retail,subscription_emp,'
      'subscription_total,listing_price,listing_gain_pct,locked,updated_at,'
      // Only the fresh/OFS split out of `details`: a few numbers, so each
      // card can show the issue size as fresh issue + offer for sale.
      'issue_split:details->issue_split';

  Future<List<Map<String, dynamic>>> fetchIpos() async {
    final rows = await _rows('/rest/v1/ipos', {
      'select': listColumns,
      'order': 'open_date.desc.nullslast',
      'limit': '500',
    });
    // Back under `details`, where the mapper reads it for the detail page.
    return [
      for (final row in rows)
        if (row.remove('issue_split') case final split?)
          {
            ...row,
            'details': {'issue_split': split},
          }
        else
          row,
    ];
  }

  Future<Map<String, dynamic>?> fetchIpo(String slug) async {
    final rows = await _rows('/rest/v1/ipos', {
      'select': '*',
      'slug': 'eq.$slug',
      'limit': '1',
    });
    return rows.isEmpty ? null : rows.first;
  }

  /// Newest first with a limit, reversed by the caller: ordering ascending
  /// with a limit would take the oldest rows, and the chart would freeze on
  /// an issue's first days once it had more readings than the limit.
  Future<List<Map<String, dynamic>>> fetchGmpHistory(
    String slug, {
    int limit = 300,
  }) => _rows('/rest/v1/gmp_history', {
    'select': 'gmp,recorded_at',
    'slug': 'eq.$slug',
    'order': 'recorded_at.desc',
    'limit': '$limit',
  });

  Future<List<Map<String, dynamic>>> fetchSubscriptionHistory(
    String slug, {
    int limit = 300,
  }) => _rows('/rest/v1/subscription_history', {
    'select': 'qib,nii,retail,total,recorded_at',
    'slug': 'eq.$slug',
    'order': 'recorded_at.desc',
    'limit': '$limit',
  });

  Future<List<Map<String, dynamic>>> fetchRecentGmpSnapshots(
    DateTime since, {
    int limit = 3000,
  }) => _rows('/rest/v1/gmp_history', {
    'select': 'slug,gmp,recorded_at',
    'recorded_at': 'gte.${since.toUtc().toIso8601String()}',
    'order': 'recorded_at.desc',
    'limit': '$limit',
  });

  Future<List<Map<String, dynamic>>> _rows(
    String path,
    Map<String, String> query,
  ) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(path, queryParameters: query);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    final body = response.data;
    // PostgREST answers some errors with an object, not a list.
    if (body is! List<Object?>) {
      throw const ParseException('Expected a list of rows.');
    }
    return [
      for (final row in body)
        if (row is Map<String, dynamic>) row,
    ];
  }
}
