import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/config_json_readers.dart';

/// The last config document that parsed, kept on the device.
///
/// The raw JSON is stored rather than the parsed model, so a newer build
/// that understands more fields reads them from the same cache instead of
/// waiting for the next fetch.
class ConfigLocalDataSource {
  const ConfigLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  /// The cached document and when it was fetched, or null if there is none
  /// or it is unreadable.
  ({Map<String, dynamic> json, DateTime? fetchedAt})? read() {
    final raw = _prefs.getString(StorageKeys.cachedConfig);
    if (raw == null) return null;
    try {
      final millis = _prefs.getInt(StorageKeys.cachedConfigAt);
      return (
        json: decodeConfigJson(raw),
        fetchedAt: millis == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
      );
    } on AppException {
      return null;
    }
  }

  Future<void> write(Map<String, dynamic> json, DateTime fetchedAt) async {
    final saved =
        await _prefs.setString(StorageKeys.cachedConfig, jsonEncode(json)) &&
        await _prefs.setInt(
          StorageKeys.cachedConfigAt,
          fetchedAt.toUtc().millisecondsSinceEpoch,
        );
    if (!saved) throw const CacheException('Could not save the config.');
  }
}
