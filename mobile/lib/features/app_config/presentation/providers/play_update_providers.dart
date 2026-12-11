import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/services/in_app_update_play_service.dart';
import '../../domain/entities/app_status.dart';
import '../../domain/entities/play_update.dart';
import '../../domain/services/play_update_service.dart';
import '../../domain/usecases/decide_play_update.dart';
import 'app_config_providers.dart';

// ---------------------------------------------------------------------------
// Wiring
// ---------------------------------------------------------------------------

/// Google Play's in-app updates on Android; nothing anywhere else.
///
/// Decided by the real OS (`dart:io`), not `defaultTargetPlatform`, so
/// widget tests, which pretend to be Android, never reach the plugin.
final playUpdateServiceProvider = Provider<PlayUpdateService>(
  (ref) => !kIsWeb && Platform.isAndroid
      ? const InAppUpdatePlayService()
      : const NoopPlayUpdateService(),
);

/// How long after one check a return to the foreground asks Play again.
final playUpdateRecheckIntervalProvider = Provider<Duration>(
  (ref) => const Duration(hours: 4),
);

// ---------------------------------------------------------------------------
// The flow
// ---------------------------------------------------------------------------

/// Where the Play update handling has got to.
///
/// Checks once at start-up (after the config on the device is read), and
/// again on [PlayUpdateController.checkIfDue]. Every failure ends in
/// [PlayUpdatePhase.idle], which hands the decision back to the config's
/// force-update page and store prompt: Play can add a smoother way to
/// update, but never block or break the app.
final playUpdateProvider =
    NotifierProvider<PlayUpdateController, PlayUpdatePhase>(
      PlayUpdateController.new,
    );

final class PlayUpdateController extends Notifier<PlayUpdatePhase> {
  /// Play normally answers in well under a second; past this, give up.
  static const Duration _checkTimeout = Duration(seconds: 15);

  DateTime? _lastCheck;
  Future<void>? _inFlight;

  /// A Play screen is up or a download we started is running.
  bool _flowRunning = false;

  @override
  PlayUpdatePhase build() {
    if (!ref.read(playUpdateServiceProvider).isSupported) {
      return PlayUpdatePhase.idle;
    }
    // After build returns, like the config: nothing here may hold up the
    // first frame.
    unawaited(Future.microtask(check));
    return PlayUpdatePhase.checking;
  }

  /// On a return to the foreground: asks Play again once the recheck
  /// interval has passed since the last time.
  Future<void> checkIfDue() async {
    final last = _lastCheck;
    if (last != null &&
        ref.read(clockProvider)().difference(last) <
            ref.read(playUpdateRecheckIntervalProvider)) {
      return;
    }
    await check();
  }

  /// Asks Play and acts on the answer. Concurrent calls share one check.
  Future<void> check() =>
      _inFlight ??= _check().whenComplete(() => _inFlight = null);

  Future<void> _check() async {
    final service = ref.read(playUpdateServiceProvider);
    if (!service.isSupported || _flowRunning) return;
    _lastCheck = ref.read(clockProvider)();
    state = PlayUpdatePhase.checking;
    try {
      // Whether this version is blocked comes from the config, so wait for
      // the copy on the device (never the network).
      await ref.read(appConfigProvider.future);
      final info = await service.check().timeout(_checkTimeout);
      if (!ref.mounted) return;
      final status = ref.read(appStatusProvider);
      final action = const DecidePlayUpdate()(
        status: status,
        info: info,
        softDeclinedFor: ref.read(softUpdateDismissedProvider),
        playDeclinedFor: ref.read(playUpdateDismissedProvider),
      );
      await _act(action, service, status, info);
    } on Object catch (error) {
      // Not installed from Play, no Play Store, offline: the config's own
      // prompts take over, silently.
      debugPrint('Play update: unavailable, using the config ($error)');
      if (ref.mounted) state = PlayUpdatePhase.idle;
    } finally {
      _flowRunning = false;
    }
  }

  Future<void> _act(
    PlayUpdateAction action,
    PlayUpdateService service,
    AppStatus status,
    PlayUpdateInfo info,
  ) async {
    switch (action) {
      case PlayUpdateAction.none:
        state = PlayUpdatePhase.idle;
      case PlayUpdateAction.promptRestart:
        state = PlayUpdatePhase.readyToInstall;
      case PlayUpdateAction.awaitDownload:
        // Still downloading from an earlier session; the next check finds
        // it finished and offers the restart.
        state = PlayUpdatePhase.updating;
      case PlayUpdateAction.immediate:
        state = PlayUpdatePhase.updating;
        _flowRunning = true;
        // On success Play restarts the app. Anything else leaves the
        // force-update page, and its store link, in place.
        await service.performImmediateUpdate();
        if (ref.mounted) state = PlayUpdatePhase.idle;
      case PlayUpdateAction.flexible:
        state = PlayUpdatePhase.updating;
        _flowRunning = true;
        final outcome = await service.startFlexibleUpdate();
        if (!ref.mounted) return;
        switch (outcome) {
          case PlayUpdateOutcome.success:
            await _declined(status, info, play: false);
            state = PlayUpdatePhase.readyToInstall;
          case PlayUpdateOutcome.denied:
            // Remembered before going idle, so the config's store prompt
            // does not pop up straight after Play's was turned down.
            await _declined(status, info, play: true);
            state = PlayUpdatePhase.idle;
          case PlayUpdateOutcome.failed:
            state = PlayUpdatePhase.idle;
        }
    }
  }

  /// Records that the reader has answered an update offer: the config's
  /// soft-update prompt for this version is spent either way, and a "no"
  /// to Play also silences Play's dialog until a newer build.
  Future<void> _declined(
    AppStatus status,
    PlayUpdateInfo info, {
    required bool play,
  }) async {
    if (status is AppStatusSoftUpdate) {
      await ref
          .read(softUpdateDismissedProvider.notifier)
          .dismiss(status.latest);
    }
    final code = info.availableVersionCode;
    if (play && code != null && ref.mounted) {
      await ref.read(playUpdateDismissedProvider.notifier).dismiss(code);
    }
  }

  /// Installs the downloaded update; Play restarts the app.
  Future<void> install() async {
    var started = false;
    try {
      started = await ref
          .read(playUpdateServiceProvider)
          .completeFlexibleUpdate();
    } on Object catch (error) {
      debugPrint('Play update: install failed ($error)');
    }
    if (!started && ref.mounted) state = PlayUpdatePhase.idle;
  }
}

/// The Play versionCode whose flexible update the reader declined.
final playUpdateDismissedProvider = NotifierProvider<PlayUpdateDismissed, int?>(
  PlayUpdateDismissed.new,
);

final class PlayUpdateDismissed extends Notifier<int?> {
  @override
  int? build() => ref
      .watch(sharedPreferencesProvider)
      .getInt(StorageKeys.playUpdateDismissedFor);

  Future<void> dismiss(int versionCode) async {
    state = versionCode;
    await ref
        .read(sharedPreferencesProvider)
        .setInt(StorageKeys.playUpdateDismissedFor, versionCode);
  }
}

/// The config's soft-update store prompt, held back while Play is being
/// asked or is running its own flow, so the two never show together.
final softUpdatePromptProvider = Provider<AppStatusSoftUpdate?>((ref) {
  final update = ref.watch(pendingSoftUpdateProvider);
  if (update == null) return null;
  return ref.watch(playUpdateProvider) == PlayUpdatePhase.idle ? update : null;
});
