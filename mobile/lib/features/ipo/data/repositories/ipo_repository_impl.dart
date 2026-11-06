import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/repositories/ipo_repository.dart';
import '../datasources/ipo_local_data_source.dart';
import '../datasources/ipo_remote_data_source.dart';
import '../models/ipo_mapper.dart';
import '../models/ipo_model.dart';

/// Network first — a live tracker must not show yesterday's GMP as today's
/// — with the last saved list as the offline fallback, labelled as such.
final class IpoRepositoryImpl implements IpoRepository {
  IpoRepositoryImpl({
    required this._remote,
    required this._local,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final IpoRemoteDataSource _remote;
  final IpoLocalDataSource _local;
  final DateTime Function() _clock;

  @override
  Future<Result<IpoListSnapshot>> getIpos() async {
    final fresh = await guard(() async {
      final rows = await _remote.fetchIpos();
      final now = _clock();
      try {
        await _local.write(rows, now);
      } on Object catch (error) {
        debugPrint('IPO list not cached: $error');
      }
      return IpoListSnapshot(ipos: _parseRows(rows), fetchedAt: now);
    });
    if (fresh.isOk) return fresh;

    final cached = _local.read();
    if (cached == null) return fresh;
    return Ok(
      IpoListSnapshot(
        ipos: _parseRows(cached.rows),
        fetchedAt: cached.savedAt,
        fromCache: true,
      ),
    );
  }

  @override
  Future<Result<Ipo>> getIpo(String slug) async {
    final fresh = await guard(() async {
      final row = await _remote.fetchIpo(slug);
      if (row == null) {
        throw const ServerException('No such IPO.', statusCode: 404);
      }
      return IpoModel.fromJson(row).toEntity();
    });
    if (fresh case Err(failure: ServerFailure(statusCode: 404))) return fresh;
    if (fresh.isOk) return fresh;

    final cached = _local.read();
    final row = cached?.rows.where((row) => row['slug'] == slug).firstOrNull;
    if (row == null) return fresh;
    try {
      return Ok(IpoModel.fromJson(row).toEntity());
    } on Object {
      return fresh;
    }
  }

  @override
  Future<Result<List<GmpPoint>>> getGmpHistory(String slug) => guard(
    () async => [
      for (final row in (await _remote.fetchGmpHistory(slug)).reversed)
        ?_tryParse(row, GmpRowModel.fromJson)?.toPoint(),
    ],
  );

  @override
  Future<Result<List<SubscriptionPoint>>> getSubscriptionHistory(String slug) =>
      guard(
        () async => [
          for (final row in (await _remote.fetchSubscriptionHistory(
            slug,
          )).reversed)
            ?_tryParse(row, SubscriptionRowModel.fromJson)?.toPoint(),
        ],
      );

  @override
  Future<Result<List<GmpSnapshot>>> getRecentGmpSnapshots() => guard(() async {
    // A day-over-day delta needs two days; three covers a weekend gap in
    // the scraper's runs.
    final since = _clock().subtract(const Duration(days: 3));
    return [
      for (final row in await _remote.fetchRecentGmpSnapshots(since))
        ?_tryParse(row, GmpRowModel.fromJson)?.toSnapshot(),
    ];
  });

  /// One malformed row costs that row, not the list.
  static List<Ipo> _parseRows(List<Map<String, dynamic>> rows) => [
    for (final row in rows) ?_tryParse(row, IpoModel.fromJson)?.toEntity(),
  ];

  static T? _tryParse<T>(
    Map<String, dynamic> row,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    try {
      return fromJson(row);
    } on Object catch (error) {
      debugPrint('Row skipped: $error');
      return null;
    }
  }
}
