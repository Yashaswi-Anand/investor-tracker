import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/repositories/app_config_repository.dart';
import '../datasources/bundled_config_data_source.dart';
import '../datasources/config_local_data_source.dart';
import '../datasources/config_remote_data_source.dart';
import '../models/app_config_mapper.dart';
import '../models/app_config_model.dart';

/// Server first for freshness, device first for speed.
///
/// [loadLastKnown] answers from the device so the first frame never waits on
/// a network. [refresh] goes to the server and caches what it gets — but
/// only after it parses, so a broken document on the server can never
/// replace a good one on the phone.
final class AppConfigRepositoryImpl implements AppConfigRepository {
  AppConfigRepositoryImpl({
    required this._remote,
    required this._local,
    required this._bundled,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ConfigRemoteDataSource _remote;
  final ConfigLocalDataSource _local;
  final BundledConfigDataSource _bundled;
  final DateTime Function() _clock;

  @override
  Future<AppConfig> loadLastKnown() async {
    final cached = _local.read();
    if (cached != null) {
      try {
        return AppConfigModel.parse(
          cached.json,
        ).toEntity(origin: ConfigOrigin.cache, fetchedAt: cached.fetchedAt);
      } on FormatException catch (error) {
        debugPrint('Cached config ignored: ${error.message}');
      }
    }
    try {
      return AppConfigModel.parse(
        await _bundled.read(),
      ).toEntity(origin: ConfigOrigin.bundled);
    } on Object catch (error) {
      // Only a broken build gets here. The app still opens, on defaults.
      debugPrint('Bundled config unreadable: $error');
      return AppConfig.fallback;
    }
  }

  @override
  Future<Result<AppConfig>> refresh() => guard(() async {
    final json = await _remote.fetch();
    final AppConfigModel model;
    try {
      model = AppConfigModel.parse(json);
    } on FormatException catch (error) {
      throw ParseException(error.message);
    }
    final fetchedAt = _clock();
    try {
      await _local.write(json, fetchedAt);
    } on CacheException catch (error) {
      // The fresh config is still good for this session; it just will not
      // survive a restart. Not worth failing the refresh over.
      debugPrint(error.message);
    }
    return model.toEntity(origin: ConfigOrigin.remote, fetchedAt: fetchedAt);
  });
}
