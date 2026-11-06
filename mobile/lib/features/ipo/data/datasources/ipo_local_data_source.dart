import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';

/// The last IPO list fetched, kept so the app opens with data offline.
///
/// Raw rows are stored, not entities: a newer build reads the same cache
/// with whatever it has learned to parse since.
class IpoLocalDataSource {
  const IpoLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  ({List<Map<String, dynamic>> rows, DateTime savedAt})? read() {
    final raw = _prefs.getString(StorageKeys.cachedIpos);
    final millis = _prefs.getInt(StorageKeys.cachedIposAt);
    if (raw == null || millis == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<Object?>) return null;
      return (
        rows: [
          for (final row in decoded)
            if (row is Map<String, dynamic>) row,
        ],
        savedAt: DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
      );
    } on FormatException {
      return null;
    }
  }

  Future<void> write(List<Map<String, dynamic>> rows, DateTime savedAt) async {
    await _prefs.setString(StorageKeys.cachedIpos, jsonEncode(rows));
    await _prefs.setInt(
      StorageKeys.cachedIposAt,
      savedAt.toUtc().millisecondsSinceEpoch,
    );
  }
}
