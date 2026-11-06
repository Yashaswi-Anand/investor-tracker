import 'package:firebase_remote_config/firebase_remote_config.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/config_json_readers.dart';
import 'config_remote_data_source.dart';

/// Fetches the config from Firebase Remote Config.
///
/// The whole document lives in one string parameter (`app_config`), so the
/// JSON shape is identical to the REST source and switching between them
/// needs no change to the document. Remote Config adds what a static file
/// cannot: conditions per platform, app version or percentage rollout.
final class FirebaseConfigDataSource implements ConfigRemoteDataSource {
  FirebaseConfigDataSource(
    this._remoteConfig, {
    required this._minimumFetchInterval,
    this.parameter = AppConstants.remoteConfigKey,
  });

  final FirebaseRemoteConfig _remoteConfig;
  final Duration _minimumFetchInterval;
  final String parameter;
  bool _configured = false;

  @override
  Future<Map<String, dynamic>> fetch() async {
    try {
      if (!_configured) {
        await _remoteConfig.setConfigSettings(
          RemoteConfigSettings(
            fetchTimeout: AppConstants.receiveTimeout,
            minimumFetchInterval: _minimumFetchInterval,
          ),
        );
        _configured = true;
      }
      await _remoteConfig.fetchAndActivate();
    } on Object catch (error) {
      throw NetworkException('Remote Config fetch failed: $error');
    }
    final raw = _remoteConfig.getString(parameter);
    if (raw.trim().isEmpty) {
      throw ParseException('Remote Config has no "$parameter" parameter.');
    }
    return decodeConfigJson(raw);
  }
}
