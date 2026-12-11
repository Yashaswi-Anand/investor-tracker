/// What Google Play says about an update for this install.
///
/// A plain copy of the plugin's answer, so the decision about what to do
/// with it can be made, and tested, without the plugin.
final class PlayUpdateInfo {
  const PlayUpdateInfo({
    this.updateAvailable = false,
    this.updateInProgress = false,
    this.immediateAllowed = false,
    this.flexibleAllowed = false,
    this.availableVersionCode,
    this.download = PlayDownload.none,
  });

  /// Play has a newer build for this install.
  final bool updateAvailable;

  /// An immediate update started earlier has not finished, and can be
  /// resumed.
  final bool updateInProgress;

  /// The full-screen, blocking update may be started.
  final bool immediateAllowed;

  /// The background download with a restart at the end may be started.
  final bool flexibleAllowed;

  /// The versionCode on offer. Meaningless when no update is available.
  final int? availableVersionCode;

  /// Where a flexible download started earlier has got to.
  final PlayDownload download;
}

/// The state of a flexible update's download.
enum PlayDownload { none, downloading, downloaded }

/// How a Play update flow the app started ended.
enum PlayUpdateOutcome {
  /// Immediate: installed (usually the app restarts before this arrives).
  /// Flexible: downloaded and ready to install.
  success,

  /// The reader said no, or backed out.
  denied,

  /// Anything else: Play could not show or run the flow.
  failed,
}

/// What to do about an update, given Play's answer and the server's config.
enum PlayUpdateAction {
  /// Leave it to the config: the force-update page or the store prompt.
  none,

  /// Run Play's full-screen update; the app cannot be used on this version.
  immediate,

  /// Ask Play to download in the background, then offer a restart.
  flexible,

  /// A download started earlier is still running; wait for it.
  awaitDownload,

  /// A download finished earlier; offer the restart that installs it.
  promptRestart,
}

/// Where the app's Play update handling has got to.
enum PlayUpdatePhase {
  /// Play is not handling anything; the config's prompts apply.
  idle,

  /// Asking Play whether there is an update.
  checking,

  /// Play's own update screen or consent dialog is up, or a download is
  /// running in the background.
  updating,

  /// Downloaded: the reader is offered a restart to install it.
  readyToInstall,
}
