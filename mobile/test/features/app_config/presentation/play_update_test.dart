import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/constants/storage_keys.dart';
import 'package:investor/core/providers/core_providers.dart';
import 'package:investor/core/utils/app_version.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/domain/entities/app_status.dart';
import 'package:investor/features/app_config/domain/entities/play_update.dart';
import 'package:investor/features/app_config/domain/services/play_update_service.dart';
import 'package:investor/features/app_config/presentation/providers/app_config_providers.dart';
import 'package:investor/features/app_config/presentation/providers/play_update_providers.dart';
import 'package:investor/features/home/presentation/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/test_app.dart';

AppVersion v(String raw) => AppVersion.tryParse(raw)!;

final forceConfig = AppConfig(update: UpdatePolicy(minVersion: v('1.2.0')));
final softConfig = AppConfig(update: UpdatePolicy(latestVersion: v('1.1.0')));

const flexibleUpdate = PlayUpdateInfo(
  updateAvailable: true,
  flexibleAllowed: true,
  availableVersionCode: 3,
);
const immediateUpdate = PlayUpdateInfo(
  updateAvailable: true,
  immediateAllowed: true,
  flexibleAllowed: true,
  availableVersionCode: 3,
);

void main() {
  group('PlayUpdateController', () {
    late DateTime now;

    Future<ProviderContainer> start({
      required AppConfig config,
      required PlayUpdateService service,
      Map<String, Object> prefs = const {},
    }) async {
      SharedPreferences.setMockInitialValues(prefs);
      final preferences = await SharedPreferences.getInstance();
      now = DateTime.utc(2026, 12, 10, 9);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          packageInfoProvider.overrideWithValue(packageInfo()),
          appConfigRepositoryProvider.overrideWithValue(
            FakeConfigRepository(config),
          ),
          playUpdateServiceProvider.overrideWithValue(service),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);
      // Building starts the first check; this waits for it to finish.
      container.read(playUpdateProvider);
      await container.read(playUpdateProvider.notifier).check();
      return container;
    }

    test('does nothing at all where Play is not available', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          playUpdateServiceProvider.overrideWithValue(
            const NoopPlayUpdateService(),
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(playUpdateProvider), PlayUpdatePhase.idle);
    });

    test('forced: runs the immediate update', () async {
      final play = FakePlayUpdateService(info: immediateUpdate);
      await start(config: forceConfig, service: play);
      expect(play.immediateCalls, 1);
      expect(play.flexibleCalls, 0);
    });

    test('forced, but immediate cancelled: the force page stays', () async {
      final play = FakePlayUpdateService(
        info: immediateUpdate,
        immediateOutcome: PlayUpdateOutcome.denied,
      );
      final container = await start(config: forceConfig, service: play);
      expect(play.immediateCalls, 1);
      expect(container.read(playUpdateProvider), PlayUpdatePhase.idle);
      expect(container.read(appStatusProvider), isA<AppStatusForceUpdate>());
    });

    test('forced, immediate not allowed: the force page stays', () async {
      final play = FakePlayUpdateService(info: flexibleUpdate);
      final container = await start(config: forceConfig, service: play);
      expect(play.immediateCalls, 0);
      expect(play.flexibleCalls, 0);
      expect(container.read(playUpdateProvider), PlayUpdatePhase.idle);
      expect(container.read(appStatusProvider), isA<AppStatusForceUpdate>());
    });

    test('soft: downloads in the background and offers a restart', () async {
      final play = FakePlayUpdateService(info: flexibleUpdate);
      final container = await start(config: softConfig, service: play);
      expect(play.flexibleCalls, 1);
      expect(
        container.read(playUpdateProvider),
        PlayUpdatePhase.readyToInstall,
      );
      // The config's own store prompt never shows on top.
      expect(container.read(softUpdatePromptProvider), isNull);

      await container.read(playUpdateProvider.notifier).install();
      expect(play.completeCalls, 1);
    });

    test('soft, Play dialog declined: remembered, no store prompt', () async {
      final play = FakePlayUpdateService(
        info: flexibleUpdate,
        flexibleOutcome: PlayUpdateOutcome.denied,
      );
      final container = await start(config: softConfig, service: play);
      expect(container.read(playUpdateProvider), PlayUpdatePhase.idle);
      expect(container.read(softUpdatePromptProvider), isNull);
      final prefs = container.read(sharedPreferencesProvider);
      expect(prefs.getString(StorageKeys.softUpdateDismissedFor), '1.1.0');
      expect(prefs.getInt(StorageKeys.playUpdateDismissedFor), 3);

      // The next check does not ask again for the same build.
      await container.read(playUpdateProvider.notifier).check();
      expect(play.flexibleCalls, 1);
    });

    test('soft, already declined in the config: Play does not ask', () async {
      final play = FakePlayUpdateService(info: flexibleUpdate);
      final container = await start(
        config: softConfig,
        service: play,
        prefs: {StorageKeys.softUpdateDismissedFor: '1.1.0'},
      );
      expect(play.flexibleCalls, 0);
      expect(container.read(playUpdateProvider), PlayUpdatePhase.idle);
    });

    test('flexible flow fails: falls back to the store prompt', () async {
      final play = FakePlayUpdateService(
        info: flexibleUpdate,
        flexibleOutcome: PlayUpdateOutcome.failed,
      );
      final container = await start(config: softConfig, service: play);
      expect(container.read(playUpdateProvider), PlayUpdatePhase.idle);
      expect(container.read(softUpdatePromptProvider)?.latest, v('1.1.0'));
    });

    test('Play throws (sideloaded, no Play Store): silent fallback', () async {
      final play = FakePlayUpdateService(
        checkError: PlatformException(code: 'ERROR_APP_NOT_OWNED'),
      );
      final container = await start(config: softConfig, service: play);
      expect(container.read(playUpdateProvider), PlayUpdatePhase.idle);
      expect(container.read(softUpdatePromptProvider)?.latest, v('1.1.0'));
      expect(play.flexibleCalls, 0);
    });

    test('Play has no update: the config prompt shows as before', () async {
      final play = FakePlayUpdateService();
      final container = await start(config: softConfig, service: play);
      expect(container.read(playUpdateProvider), PlayUpdatePhase.idle);
      expect(container.read(softUpdatePromptProvider)?.latest, v('1.1.0'));
    });

    test('a download finished earlier is offered straight away', () async {
      final play = FakePlayUpdateService(
        info: const PlayUpdateInfo(download: PlayDownload.downloaded),
      );
      final container = await start(config: const AppConfig(), service: play);
      expect(
        container.read(playUpdateProvider),
        PlayUpdatePhase.readyToInstall,
      );
      expect(play.flexibleCalls, 0);
    });

    test(
      'a return to the foreground asks again only every few hours',
      () async {
        final play = FakePlayUpdateService();
        final container = await start(config: const AppConfig(), service: play);
        final controller = container.read(playUpdateProvider.notifier);
        expect(play.checks, 1);

        now = now.add(const Duration(hours: 1));
        await controller.checkIfDue();
        expect(play.checks, 1);

        now = now.add(const Duration(hours: 4));
        await controller.checkIfDue();
        expect(play.checks, 2);
      },
    );
  });

  group('in the app', () {
    testWidgets('a finished download offers a restart, not the store', (
      tester,
    ) async {
      final play = FakePlayUpdateService(info: flexibleUpdate);
      await pumpInvestorApp(
        tester,
        config: softConfig,
        playUpdateService: play,
      );
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.text('Update ready'), findsOneWidget);
      expect(find.text('Update available'), findsNothing);

      await tester.tap(find.text('Restart'));
      await tester.pumpAndSettle();
      expect(play.completeCalls, 1);
    });

    testWidgets('without Play, the store prompt shows as before', (
      tester,
    ) async {
      final play = FakePlayUpdateService(
        checkError: PlatformException(code: 'ERROR_APP_NOT_OWNED'),
      );
      await pumpInvestorApp(
        tester,
        config: softConfig,
        playUpdateService: play,
      );
      expect(find.text('Update available'), findsOneWidget);
      expect(find.text('Update ready'), findsNothing);
    });

    testWidgets('forced, immediate cancelled: the force page remains', (
      tester,
    ) async {
      final play = FakePlayUpdateService(
        info: immediateUpdate,
        immediateOutcome: PlayUpdateOutcome.denied,
      );
      await pumpInvestorApp(
        tester,
        config: forceConfig,
        playUpdateService: play,
      );
      expect(play.immediateCalls, 1);
      expect(find.text('Update required'), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);
    });
  });
}
