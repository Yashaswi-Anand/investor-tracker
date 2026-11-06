import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/config_json_readers.dart';

/// The config shipped inside the app: what a first launch shows offline.
class BundledConfigDataSource {
  const BundledConfigDataSource(
    this._bundle, {
    this.assetPath = AppConstants.bundledConfigAsset,
  });

  final AssetBundle _bundle;
  final String assetPath;

  Future<Map<String, dynamic>> read() async =>
      decodeConfigJson(await _bundle.loadString(assetPath));
}
