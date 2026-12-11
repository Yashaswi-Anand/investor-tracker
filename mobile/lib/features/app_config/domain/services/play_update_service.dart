import '../entities/play_update.dart';

/// Google Play's in-app update API, behind an interface so tests, iOS and
/// builds not installed from Play never reach the plugin.
abstract interface class PlayUpdateService {
  /// Whether Play updates can exist on this platform at all.
  bool get isSupported;

  /// Asks Play about an update. Throws when Play cannot answer: a debug or
  /// sideloaded build, no Play Store, no network.
  Future<PlayUpdateInfo> check();

  /// Runs the full-screen update. [check] must have been called first.
  Future<PlayUpdateOutcome> performImmediateUpdate();

  /// Asks for consent, then downloads in the background. Completes with
  /// [PlayUpdateOutcome.success] once the download has finished.
  Future<PlayUpdateOutcome> startFlexibleUpdate();

  /// Installs a finished flexible download; the app restarts. False if it
  /// could not be started.
  Future<bool> completeFlexibleUpdate();
}

/// For every platform without Google Play: there is never an update.
final class NoopPlayUpdateService implements PlayUpdateService {
  const NoopPlayUpdateService();

  @override
  bool get isSupported => false;

  @override
  Future<PlayUpdateInfo> check() async => const PlayUpdateInfo();

  @override
  Future<PlayUpdateOutcome> performImmediateUpdate() async =>
      PlayUpdateOutcome.failed;

  @override
  Future<PlayUpdateOutcome> startFlexibleUpdate() async =>
      PlayUpdateOutcome.failed;

  @override
  Future<bool> completeFlexibleUpdate() async => false;
}
