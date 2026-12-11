import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

import '../../domain/entities/play_update.dart';
import '../../domain/services/play_update_service.dart';

/// Google Play's in-app updates, through the `in_app_update` plugin.
///
/// Only works in a build installed from Play: anything else (a debug run, a
/// sideloaded APK, a phone without the Play Store) makes [check] throw,
/// which the caller treats as "no update from Play".
final class InAppUpdatePlayService implements PlayUpdateService {
  const InAppUpdatePlayService();

  @override
  bool get isSupported => true;

  @override
  Future<PlayUpdateInfo> check() async {
    final info = await InAppUpdate.checkForUpdate();
    return PlayUpdateInfo(
      updateAvailable:
          info.updateAvailability == UpdateAvailability.updateAvailable,
      updateInProgress:
          info.updateAvailability ==
          UpdateAvailability.developerTriggeredUpdateInProgress,
      immediateAllowed: info.immediateUpdateAllowed,
      flexibleAllowed: info.flexibleUpdateAllowed,
      availableVersionCode: info.availableVersionCode,
      download: switch (info.installStatus) {
        InstallStatus.downloaded => PlayDownload.downloaded,
        InstallStatus.pending ||
        InstallStatus.downloading => PlayDownload.downloading,
        _ => PlayDownload.none,
      },
    );
  }

  @override
  Future<PlayUpdateOutcome> performImmediateUpdate() =>
      _run(InAppUpdate.performImmediateUpdate);

  @override
  Future<PlayUpdateOutcome> startFlexibleUpdate() =>
      _run(InAppUpdate.startFlexibleUpdate);

  @override
  Future<bool> completeFlexibleUpdate() async {
    try {
      // The plugin never answers this call when it works, because the app
      // is restarted by Play; only a failure comes back. So wait briefly
      // for an error and otherwise assume the install is under way.
      await InAppUpdate.completeFlexibleUpdate().timeout(
        const Duration(seconds: 5),
      );
      return true;
    } on TimeoutException {
      return true;
    } on Object catch (error) {
      debugPrint('Play update: could not install: $error');
      return false;
    }
  }

  static Future<PlayUpdateOutcome> _run(
    Future<AppUpdateResult> Function() flow,
  ) async {
    try {
      return switch (await flow()) {
        AppUpdateResult.success => PlayUpdateOutcome.success,
        AppUpdateResult.userDeniedUpdate => PlayUpdateOutcome.denied,
        AppUpdateResult.inAppUpdateFailed => PlayUpdateOutcome.failed,
      };
    } on Object catch (error) {
      debugPrint('Play update: flow failed: $error');
      return PlayUpdateOutcome.failed;
    }
  }
}
