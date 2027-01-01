import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/errors/failure.dart';
import 'package:investor/core/providers/core_providers.dart';
import 'package:investor/core/result/result.dart';
import 'package:investor/core/router/app_router.dart';
import 'package:investor/core/widgets/skeleton.dart';
import 'package:investor/features/ads/ad_rules.dart';
import 'package:investor/features/ads/ad_slot.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/ipo/presentation/pages/ipo_detail_page.dart';
import 'package:investor/features/ipo/presentation/pages/ipo_list_page.dart';
import 'package:investor/features/notifications/domain/notification_settings.dart';
import 'package:investor/features/notifications/domain/sent_alert.dart';
import 'package:investor/features/notifications/presentation/notification_history_page.dart';
import 'package:investor/features/notifications/presentation/notification_providers.dart';
import 'package:investor/features/notifications/presentation/notification_settings_page.dart';
import 'package:investor/features/notifications/presentation/push_messages.dart';
import 'package:investor/features/settings/presentation/delete_data_page.dart';
import 'package:investor/features/settings/presentation/settings_page.dart';
import 'package:investor/l10n/gen/app_localizations.dart';

import '../../helpers/ipo_fixtures.dart';
import '../../helpers/test_app.dart';

/// A repository with a scriptable permission and save result.
final class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository({
    this.available = true,
    this.current = PushPermission.notDetermined,
    this.answer = PushPermission.granted,
  });

  @override
  final bool available;
  PushPermission current;
  PushPermission answer;
  Result<void> saveResult = const Ok(null);
  NotificationSettings stored = NotificationSettings.initial;
  final List<NotificationSettings> saved = [];
  int prompts = 0;

  @override
  String get deviceId => 'AAAAAAAAAAAAAAAAAAAAAA';

  @override
  NotificationSettings loadLocal() => stored;

  @override
  Future<PushPermission> permission() async => current;

  @override
  Future<PushPermission> requestPermission() async {
    prompts++;
    current = answer;
    return answer;
  }

  @override
  Future<Result<void>> save(NotificationSettings settings) async {
    saved.add(settings);
    if (saveResult.isOk) stored = settings;
    return saveResult;
  }

  @override
  Future<void> refreshRegistration() async {}

  int deletions = 0;

  @override
  Future<Result<void>> deleteDeviceData() async {
    deletions++;
    stored = NotificationSettings.initial;
    return const Ok(null);
  }
}

ProviderContainer container(FakeNotificationRepository repo) {
  final c = ProviderContainer(
    overrides: [notificationRepositoryProvider.overrideWithValue(repo)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('NotificationSettings', () {
    test('starts off with every type on', () {
      final initial = NotificationSettings.initial;
      expect(initial.enabled, isFalse);
      expect(initial.prefs.values, everyElement(isTrue));
    });

    test('round-trips the shape the website and scheduler use', () {
      final settings = NotificationSettings.initial.copyWith(
        enabled: true,
        type: NotificationType.ipoOpen,
        value: false,
      );
      final json = settings.toJson();
      expect(json['enabled'], isTrue);
      expect((json['prefs']! as Map)['ipo_open'], isFalse);
      expect(NotificationSettings.fromJson(json), settings);
    });

    test('reads tolerantly: junk and missing keys become on', () {
      final settings = NotificationSettings.fromJson({
        'enabled': 'yes',
        'prefs': {'listing': false, 'allotment': 'no', 'mystery': false},
      });
      expect(settings.enabled, isFalse);
      expect(settings.prefs[NotificationType.listing], isFalse);
      expect(settings.prefs[NotificationType.allotment], isTrue);
      expect(
        NotificationSettings.fromJson('nope'),
        NotificationSettings.initial,
      );
    });

    test('master off overrides without erasing choices', () {
      final off = NotificationSettings.initial.copyWith(
        type: NotificationType.listing,
        value: false,
      );
      expect(off.wants(NotificationType.ipoOpen), isFalse);
      final on = off.copyWith(enabled: true);
      expect(on.wants(NotificationType.ipoOpen), isTrue);
      expect(on.wants(NotificationType.listing), isFalse);
    });
  });

  group('NotificationController', () {
    test('enabling asks permission once, then saves', () async {
      final repo = FakeNotificationRepository();
      final c = container(repo);
      await c.read(notificationControllerProvider.future);

      final result = await c
          .read(notificationControllerProvider.notifier)
          .setEnabled(true);

      expect(result, PushPermission.granted);
      expect(repo.prompts, 1);
      expect(repo.saved.last.enabled, isTrue);
      expect(c.read(notificationControllerProvider).value!.active, isTrue);
    });

    test('a refusal leaves everything off and saves nothing', () async {
      final repo = FakeNotificationRepository(answer: PushPermission.denied);
      final c = container(repo);
      await c.read(notificationControllerProvider.future);

      await c.read(notificationControllerProvider.notifier).setEnabled(true);

      expect(repo.saved, isEmpty);
      final state = c.read(notificationControllerProvider).value!;
      expect(state.active, isFalse);
      expect(state.permission, PushPermission.denied);
    });

    test('a failed save moves the switch back and reports it', () async {
      final repo = FakeNotificationRepository(current: PushPermission.granted)
        ..stored = NotificationSettings.initial.copyWith(enabled: true)
        ..saveResult = const Err(NetworkFailure('offline'));
      final c = container(repo);
      await c.read(notificationControllerProvider.future);

      await c
          .read(notificationControllerProvider.notifier)
          .setType(NotificationType.listing, false);

      final state = c.read(notificationControllerProvider).value!;
      expect(state.settings.prefs[NotificationType.listing], isTrue);
      expect(state.lastFailure, isA<NetworkFailure>());
    });

    test('master off keeps the individual choices', () async {
      final repo = FakeNotificationRepository(current: PushPermission.granted)
        ..stored = NotificationSettings.initial
            .copyWith(enabled: true)
            .copyWith(type: NotificationType.allotment, value: false);
      final c = container(repo);
      await c.read(notificationControllerProvider.future);

      await c.read(notificationControllerProvider.notifier).setEnabled(false);

      expect(repo.saved.last.enabled, isFalse);
      expect(repo.saved.last.prefs[NotificationType.allotment], isFalse);
    });
  });

  group('Notification screens', () {
    Future<void> pumpPage(
      WidgetTester tester,
      FakeNotificationRepository repo, {
      Future<List<SentAlert>> Function()? history,
    }) => tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(repo),
          alertHistoryProvider.overrideWith(
            (ref) => history?.call() ?? Future.value(const <SentAlert>[]),
          ),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 10, 6)),
          // Where the ads sit is what is tested, not loading one.
          adUnitProvider.overrideWith((ref, placement) => null),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: history != null
              ? const NotificationHistoryPage()
              : const Scaffold(
                  body: SingleChildScrollView(
                    child: NotificationSettingsSection(),
                  ),
                ),
        ),
      ),
    );

    testWidgets('recent alerts list what was sent, newest first', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpPage(
        tester,
        FakeNotificationRepository(),
        history: () async => [
          SentAlert(
            key: 'encube:listing:2026-12-10',
            type: NotificationType.listing,
            title: 'Encube Ethicals lists today',
            body: 'Shares start trading today.',
            url: '/ipo/encube',
            sentAt: DateTime.utc(2026, 12, 10, 4, 55),
          ),
        ],
      );
      await tester.pumpAndSettle();
      expect(find.text('Encube Ethicals lists today'), findsOneWidget);
      expect(find.text('Shares start trading today.'), findsOneWidget);
      expect(find.text('1 hour ago'), findsOneWidget);
      // Grouped under its day, with its kind named.
      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('Listing date'), findsOneWidget);
    });

    testWidgets('recent alerts: a banner on top, an ad after every fourth', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpPage(
        tester,
        FakeNotificationRepository(),
        history: () async => [
          for (var i = 0; i < 8; i++)
            SentAlert(
              key: 'alert-$i',
              type: NotificationType.listing,
              title: 'Alert $i',
              body: 'Body.',
              url: '/ipo/a',
              sentAt: DateTime.utc(2026, 12, 10, 4, 55),
            ),
        ],
      );
      await tester.pumpAndSettle();
      Finder slot(AdPlacement placement) => find.byWidgetPredicate(
        (widget) => widget is AdSlot && widget.placement == placement,
      );
      double top(Finder finder) => tester.getTopLeft(finder).dy;
      expect(
        top(slot(AdPlacement.alertsTop)),
        lessThanOrEqualTo(top(find.text('TODAY'))),
      );
      // One after the fourth; the eighth is the last, so none follows it.
      final ad = slot(AdPlacement.alertsList);
      expect(ad, findsOneWidget);
      expect(top(find.text('Alert 3')), lessThan(top(ad)));
      expect(top(find.text('Alert 4')), greaterThanOrEqualTo(top(ad)));
    });

    testWidgets('recent alerts: no ad on an empty page', (tester) async {
      await pumpPage(
        tester,
        FakeNotificationRepository(),
        history: () async => const [],
      );
      await tester.pumpAndSettle();
      expect(find.byType(AdSlot), findsNothing);
    });

    testWidgets('recent alerts: skeleton while loading, no spinner', (
      tester,
    ) async {
      final pending = Completer<List<SentAlert>>();
      await pumpPage(
        tester,
        FakeNotificationRepository(),
        history: () => pending.future,
      );
      await tester.pump();
      expect(find.byType(AlertTileSkeleton), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      pending.complete(const []);
      await tester.pumpAndSettle();
      expect(find.byType(AlertTileSkeleton), findsNothing);
    });

    testWidgets('recent alerts: nothing sent yet', (tester) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpPage(
        tester,
        FakeNotificationRepository(),
        history: () async => const [],
      );
      await tester.pumpAndSettle();
      expect(find.text('No alerts have been sent yet.'), findsOneWidget);
    });

    testWidgets('recent alerts: a failed load offers a retry', (tester) async {
      tester.view.physicalSize = const Size(1080, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpPage(
        tester,
        FakeNotificationRepository(),
        history: () => Future.error(const NetworkFailure('offline')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Could not load recent alerts.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('a build without Firebase says so and locks the switches', (
      tester,
    ) async {
      await pumpPage(tester, FakeNotificationRepository(available: false));
      await tester.pumpAndSettle();
      expect(
        find.text("Notifications aren't set up in this build yet."),
        findsOneWidget,
      );
      final master = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile).first,
      );
      expect(master.onChanged, isNull);
    });

    testWidgets('turning on enables the six switches', (tester) async {
      final repo = FakeNotificationRepository();
      await pumpPage(tester, repo);
      await tester.pumpAndSettle();
      expect(
        find.text('Your phone will ask for permission when you turn this on.'),
        findsOneWidget,
      );
      SwitchListTile tile(String label) => tester.widget<SwitchListTile>(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(SwitchListTile),
        ),
      );
      // Off: the per-type switches are folded away, not just greyed out.
      expect(find.text('Closes today'), findsNothing);

      await tester.tap(find.text('IPO alerts'));
      await tester.pumpAndSettle();

      expect(repo.prompts, 1);
      expect(find.text('On for this phone.'), findsOneWidget);
      expect(tile('Closes today').onChanged, isNotNull);

      await tester.tap(find.text('Closes today'));
      await tester.pumpAndSettle();
      expect(repo.saved.last.prefs[NotificationType.ipoClosing], isFalse);
    });

    testWidgets('blocked permission explains and offers settings', (
      tester,
    ) async {
      await pumpPage(
        tester,
        FakeNotificationRepository(current: PushPermission.denied),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Notifications are blocked for IPO Investor'),
        findsOneWidget,
      );
      expect(find.text('Open settings'), findsOneWidget);
    });
  });

  testWidgets(
    'tapping an alert while settings is open opens the target, no crash',
    (tester) async {
      await pumpInvestorApp(
        tester,
        config: const AppConfig(),
        ipoRepository: FakeIpoRepository(ipos: [openMainboard()]),
      );
      final router = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(routerProvider);
      // The exact path that crashed on the phone: settings on top, then a
      // grouped alert linking to the IPO tab — and again, as a second tap.
      unawaited(router.push('/settings/notifications'));
      await tester.pumpAndSettle();
      openPushLink(router, '/ipo');
      await tester.pumpAndSettle();
      openPushLink(router, '/ipo');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(IpoListPage), findsOneWidget);

      // A single-IPO alert lands on its detail, over the tabs.
      unawaited(router.push('/settings/notifications'));
      await tester.pumpAndSettle();
      openPushLink(router, '/ipo/alpha-tech');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(IpoDetailPage), findsOneWidget);

      // The allotment check is switched off: its link lands on the list.
      openPushLink(router, '/allotment');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(router.routeInformationProvider.value.uri.path, '/ipo');
    },
  );

  testWidgets('the bell on Home opens the alert history', (tester) async {
    await pumpInvestorApp(tester, config: const AppConfig());
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationHistoryPage), findsOneWidget);
    expect(find.byType(NotificationSettingsSection), findsNothing);
    expect(rootNavigatorKey.currentState!.canPop(), isTrue);
  });

  testWidgets('the gear on Home opens settings, without the history', (
    tester,
  ) async {
    await pumpInvestorApp(tester, config: const AppConfig());
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(NotificationSettingsSection), findsOneWidget);
    expect(find.byType(NotificationHistoryPage), findsNothing);
    // Not configured in tests: the honest message, no crash.
    expect(
      find.text("Notifications aren't set up in this build yet."),
      findsOneWidget,
    );
    expect(rootNavigatorKey.currentState!.canPop(), isTrue);
  });

  testWidgets('Settings leads to deleting this phone\'s data', (tester) async {
    final repo = FakeNotificationRepository(current: PushPermission.granted)
      ..stored = NotificationSettings.initial.copyWith(enabled: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(repo),
          alertHistoryProvider.overrideWith(
            (ref) => Future.value(const <SentAlert>[]),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DeleteDataPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Open account deletion page'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('delete-device-data')));
    await tester.pumpAndSettle();
    // Nothing is deleted until the dialog is confirmed.
    expect(repo.deletions, 0);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(repo.deletions, 1);
    expect(repo.stored.enabled, isFalse);
    expect(find.text('Deleted'), findsWidgets);
  });
}
