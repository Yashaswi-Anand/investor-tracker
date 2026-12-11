import '../../../../core/utils/app_version.dart';
import '../entities/app_status.dart';
import '../entities/play_update.dart';

/// Decides what to ask Google Play for, given the config's verdict on this
/// version and Play's answer.
///
/// Play only ever adds to the config's gate, never removes it: when Play
/// cannot help ([info] is null, or it has nothing allowed to offer) the
/// answer is [PlayUpdateAction.none] and the force-update page or the store
/// prompt carries on exactly as before.
final class DecidePlayUpdate {
  const DecidePlayUpdate();

  /// [softDeclinedFor] is the config version whose soft-update prompt was
  /// declined; [playDeclinedFor] the Play versionCode whose flexible update
  /// was declined. Either one keeps the flexible flow from asking again.
  PlayUpdateAction call({
    required AppStatus status,
    required PlayUpdateInfo? info,
    AppVersion? softDeclinedFor,
    int? playDeclinedFor,
  }) {
    if (info == null) return PlayUpdateAction.none;
    // Updating into an app that is switched off helps no one.
    if (status is AppStatusMaintenance) return PlayUpdateAction.none;

    // Already downloaded: a restart installs it, whatever else is true.
    if (info.download == PlayDownload.downloaded) {
      return PlayUpdateAction.promptRestart;
    }

    if (status is AppStatusForceUpdate) {
      final offered = info.updateAvailable || info.updateInProgress;
      // Without an immediate update the force page, with its store link,
      // stays the way out.
      return offered && info.immediateAllowed
          ? PlayUpdateAction.immediate
          : PlayUpdateAction.none;
    }

    if (info.download == PlayDownload.downloading) {
      return PlayUpdateAction.awaitDownload;
    }
    if (!info.updateAvailable || !info.flexibleAllowed) {
      return PlayUpdateAction.none;
    }

    if (status is AppStatusSoftUpdate &&
        softDeclinedFor != null &&
        !(softDeclinedFor < status.latest)) {
      return PlayUpdateAction.none;
    }
    final code = info.availableVersionCode;
    if (playDeclinedFor != null && (code == null || code <= playDeclinedFor)) {
      return PlayUpdateAction.none;
    }
    return PlayUpdateAction.flexible;
  }
}
