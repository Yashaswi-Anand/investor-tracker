import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/utils/app_version.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/domain/entities/app_status.dart';
import 'package:investor/features/app_config/domain/entities/play_update.dart';
import 'package:investor/features/app_config/domain/usecases/decide_play_update.dart';

AppVersion v(String raw) => AppVersion.tryParse(raw)!;

void main() {
  const decide = DecidePlayUpdate();
  const ok = AppStatusOk();
  const force = AppStatusForceUpdate(UpdatePolicy());
  final soft = AppStatusSoftUpdate(const UpdatePolicy(), v('1.1.0'));
  const maintenance = AppStatusMaintenance(MaintenanceInfo(enabled: true));

  const both = PlayUpdateInfo(
    updateAvailable: true,
    immediateAllowed: true,
    flexibleAllowed: true,
    availableVersionCode: 3,
  );
  const flexibleOnly = PlayUpdateInfo(
    updateAvailable: true,
    flexibleAllowed: true,
    availableVersionCode: 3,
  );
  const nothing = PlayUpdateInfo();

  group('without an answer from Play, the config decides', () {
    test('no info means no Play flow, whatever the status', () {
      for (final status in [ok, force, soft, maintenance]) {
        expect(decide(status: status, info: null), PlayUpdateAction.none);
      }
    });

    test('Play with no update leaves the soft prompt to the config', () {
      expect(decide(status: soft, info: nothing), PlayUpdateAction.none);
    });

    test('maintenance outranks any update', () {
      expect(decide(status: maintenance, info: both), PlayUpdateAction.none);
    });
  });

  group('forced update', () {
    test('runs the immediate update when Play allows it', () {
      expect(decide(status: force, info: both), PlayUpdateAction.immediate);
    });

    test('resumes an immediate update already in progress', () {
      const inProgress = PlayUpdateInfo(
        updateInProgress: true,
        immediateAllowed: true,
      );
      expect(
        decide(status: force, info: inProgress),
        PlayUpdateAction.immediate,
      );
    });

    test('falls back to the force page when immediate is not allowed', () {
      expect(decide(status: force, info: flexibleOnly), PlayUpdateAction.none);
    });

    test('falls back to the force page when Play has no update yet', () {
      const notYet = PlayUpdateInfo(immediateAllowed: true);
      expect(decide(status: force, info: notYet), PlayUpdateAction.none);
    });

    test('is never offered as a flexible update', () {
      expect(
        decide(status: force, info: flexibleOnly),
        isNot(PlayUpdateAction.flexible),
      );
    });
  });

  group('flexible update', () {
    test('runs for a soft update when Play allows it', () {
      expect(decide(status: soft, info: both), PlayUpdateAction.flexible);
    });

    test('runs when Play has an update the config does not know about', () {
      expect(decide(status: ok, info: flexibleOnly), PlayUpdateAction.flexible);
    });

    test('does not run when flexible is not allowed', () {
      const immediateOnly = PlayUpdateInfo(
        updateAvailable: true,
        immediateAllowed: true,
      );
      expect(decide(status: soft, info: immediateOnly), PlayUpdateAction.none);
    });

    test('respects a declined soft-update prompt for that version', () {
      expect(
        decide(status: soft, info: both, softDeclinedFor: v('1.1.0')),
        PlayUpdateAction.none,
      );
      expect(
        decide(status: soft, info: both, softDeclinedFor: v('1.2.0')),
        PlayUpdateAction.none,
      );
    });

    test('asks again when the config names a newer version', () {
      expect(
        decide(status: soft, info: both, softDeclinedFor: v('1.0.5')),
        PlayUpdateAction.flexible,
      );
    });

    test('respects a declined Play dialog for that build', () {
      expect(
        decide(status: ok, info: flexibleOnly, playDeclinedFor: 3),
        PlayUpdateAction.none,
      );
      expect(
        decide(status: soft, info: both, playDeclinedFor: 3),
        PlayUpdateAction.none,
      );
    });

    test('asks again for a newer Play build', () {
      expect(
        decide(status: ok, info: flexibleOnly, playDeclinedFor: 2),
        PlayUpdateAction.flexible,
      );
    });
  });

  group('a download from an earlier session', () {
    test('finished: offers the restart', () {
      const downloaded = PlayUpdateInfo(download: PlayDownload.downloaded);
      expect(
        decide(status: ok, info: downloaded),
        PlayUpdateAction.promptRestart,
      );
      // Even when declined or forced: a restart is the quickest way out.
      expect(
        decide(status: force, info: downloaded),
        PlayUpdateAction.promptRestart,
      );
      expect(
        decide(status: soft, info: downloaded, softDeclinedFor: v('1.1.0')),
        PlayUpdateAction.promptRestart,
      );
    });

    test('still running: waits for it rather than starting another', () {
      const downloading = PlayUpdateInfo(
        updateAvailable: true,
        flexibleAllowed: true,
        download: PlayDownload.downloading,
      );
      expect(
        decide(status: soft, info: downloading),
        PlayUpdateAction.awaitDownload,
      );
    });
  });
}
