import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/constants/storage_keys.dart';
import 'package:investor/core/providers/core_providers.dart';
import 'package:investor/features/ads/ad_rules.dart';
import 'package:investor/features/ads/ad_slot.dart';
import 'package:investor/features/ads/leave_ad.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/presentation/providers/app_config_providers.dart';
import 'package:investor/l10n/gen/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sampleApp = 'ca-app-pub-3940256099942544~3347511713';
const _sampleUnit = 'ca-app-pub-3940256099942544/9214589741';
// Shaped like real ids; not anybody's account.
const _app = 'ca-app-pub-1234567890123456~1234567890';
const _unit = 'ca-app-pub-1234567890123456/1234567890';

AdSettings settings({
  bool enabled = true,
  bool isProduction = true,
  String appId = _app,
  String unit = _unit,
}) => AdSettings(
  enabled: enabled,
  isProduction: isProduction,
  appId: appId,
  units: {AdPlacement.ipoList: unit},
);

String? ask(AdSettings s, {bool server = true}) =>
    s.unitFor(AdPlacement.ipoList, allowedByServer: server);

PackageInfo info({String? store = 'com.android.vending'}) => PackageInfo(
  appName: 'IPO Investor',
  packageName: 'com.socialriser.investor',
  version: '1.0.0',
  buildNumber: '1',
  installerStore: store,
);

/// Counts what it was asked for and what was shown.
final class FakeAds {
  final List<String> asked = [];
  int shown = 0;
  int dropped = 0;

  Future<FullScreenAd?> load(String unit, {required bool sample}) async {
    asked.add(unit);
    return _FakeAd(this);
  }
}

final class _FakeAd implements FullScreenAd {
  _FakeAd(this.ads);

  final FakeAds ads;

  @override
  void show() => ads.shown++;

  @override
  void dispose() => ads.dropped++;
}

Future<ProviderContainer> container({
  FakeAds? ads,
  String? store = 'com.android.vending',
  bool server = true,
  DateTime Function()? clock,
}) async {
  SharedPreferences.setMockInitialValues({});
  final result = ProviderContainer(
    overrides: [
      adSettingsProvider.overrideWithValue(
        const AdSettings(
          enabled: true,
          isProduction: true,
          appId: _app,
          units: {
            AdPlacement.ipoList: _unit,
            AdPlacement.homeTop: _unit,
            AdPlacement.ipoLeave: _unit,
          },
        ),
      ),
      configOrFallbackProvider.overrideWithValue(
        AppConfig(featureFlags: {'show_ads': server}),
      ),
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
      packageInfoProvider.overrideWithValue(info(store: store)),
      if (clock != null) clockProvider.overrideWithValue(clock),
      if (ads != null) fullScreenAdLoaderProvider.overrideWithValue(ads.load),
    ],
  );
  addTearDown(result.dispose);
  return result;
}

void main() {
  test('every gate alone keeps ads off', () {
    expect(ask(settings()), _unit);
    expect(ask(settings(enabled: false)), isNull);
    expect(ask(settings(), server: false), isNull);
    expect(ask(settings(appId: '')), isNull);
    expect(ask(settings(unit: '')), isNull);
    expect(ask(settings(unit: _app)), isNull);
    expect(
      settings().unitFor(AdPlacement.article, allowedByServer: true),
      isNull,
      reason: 'a placement with no unit of its own shows nothing',
    );
  });

  test("Google's sample ads show in dev and never in production", () {
    expect(ask(settings(appId: _sampleApp, unit: _sampleUnit)), isNull);
    expect(ask(settings(unit: _sampleUnit)), isNull);
    expect(
      ask(settings(isProduction: false, appId: _sampleApp, unit: _sampleUnit)),
      _sampleUnit,
    );
  });

  test('a tester gets test ads, through the same gates', () {
    String? tester(AdSettings s, {bool server = true}) =>
        s.unitFor(AdPlacement.ipoList, allowedByServer: server, tester: true);
    expect(tester(settings()), _sampleUnit);
    expect(tester(settings(), server: false), isNull);
    expect(tester(settings(enabled: false)), isNull);
    expect(tester(settings(unit: '')), isNull);
  });

  test('a reader gets real ads; the switch makes the phone a tester', () async {
    final c = await container();
    expect(c.read(adTesterProvider), isFalse);
    for (final p in [AdPlacement.ipoList, AdPlacement.homeTop]) {
      expect(c.read(adUnitProvider(p)), _unit);
    }
    await c.read(adTesterProvider.notifier).toggle();
    expect(
      c.read(sharedPreferencesProvider).getBool(StorageKeys.adTester),
      isTrue,
    );
    for (final p in [
      AdPlacement.ipoList,
      AdPlacement.homeTop,
      AdPlacement.ipoLeave,
    ]) {
      expect(c.read(adUnitProvider(p)), p.format.testUnit);
    }
    await c.read(adTesterProvider.notifier).toggle();
    expect(c.read(adUnitProvider(AdPlacement.homeTop)), _unit);
  });

  test('a production build not from Google Play only shows test ads', () async {
    for (final store in [null, 'com.google.android.packageinstaller']) {
      final c = await container(store: store);
      expect(c.read(adTesterProvider), isTrue);
      await c.read(adTesterProvider.notifier).toggle();
      await c.read(adTesterProvider.notifier).toggle();
      expect(c.read(adTesterProvider), isTrue);
    }
  });

  test('ads follow every fourth card, never the last one', () {
    List<int> after(int count) => [
      for (var i = 0; i < count; i++)
        if (adFollowsCard(i, count)) i,
    ];
    expect(after(0), isEmpty);
    expect(after(4), isEmpty);
    expect(after(5), [3]);
    expect(after(12), [3, 7]);
    expect(after(13), [3, 7, 11]);
    expect(after(400), hasLength(adsPerList));
  });

  test('only a long article has an ad inside its text', () {
    expect(adParagraph(const []), isNull);
    expect(adParagraph(['a' * 2000, 'b']), isNull);
    expect(adParagraph(['a' * 200, 'b' * 200, 'c' * 200]), isNull);
    expect(adParagraph(['a' * 400, 'b' * 400, 'c' * 400]), 1);
    expect(adParagraph(List.filled(4, 'a' * 300)), 2);
  });

  test('the full-screen ad: every third IPO page, three minutes apart, only '
      'when leaving', () async {
    var now = DateTime(2026, 12, 31, 10);
    final ads = FakeAds();
    final c = await container(ads: ads, clock: () => now);
    final leave = c.read(leaveAdProvider);

    Future<void> visit() async {
      final before = ads.shown;
      await leave.opened();
      expect(ads.shown, before, reason: 'nothing on the way in');
      leave.left();
    }

    await visit();
    await visit();
    expect(ads.asked, isEmpty, reason: 'not fetched before it can show');
    expect(ads.shown, 0);
    await visit();
    expect((ads.asked.length, ads.shown), (1, 1));

    // Three more at once: the pages are there, the minutes are not.
    for (var i = 0; i < 3; i++) {
      await visit();
    }
    expect(ads.shown, 1);
    now = now.add(const Duration(minutes: 3));
    await visit();
    expect((ads.asked.length, ads.shown), (2, 2), reason: 'the kept ad');
  });

  test('the full-screen ad: a stale or a real one is dropped', () async {
    var now = DateTime(2026, 12, 31, 10);
    final ads = FakeAds();
    final c = await container(ads: ads, clock: () => now);
    final leave = c.read(leaveAdProvider)
      ..left()
      ..left();
    await leave.opened();
    expect(ads.asked, [_unit]);

    // The phone becomes a tester's while a real ad waits.
    await c.read(adTesterProvider.notifier).toggle();
    leave.left();
    expect(ads.shown, 0);
    await leave.opened();
    expect(ads.dropped, 1);
    expect(ads.asked.last, AdFormat.fullScreen.testUnit);

    now = now.add(const Duration(hours: 1));
    leave.left();
    expect(ads.shown, 0, reason: 'older than Google allows');
  });

  test('the full-screen ad: never asked for while ads are off', () async {
    final ads = FakeAds();
    final c = await container(ads: ads, server: false);
    final leave = c.read(leaveAdProvider);
    for (var i = 0; i < 5; i++) {
      await leave.opened();
      leave.left();
    }
    expect((ads.asked.length, ads.shown), (0, 0));
  });

  testWidgets('going back counts as leaving; being replaced does not', (
    tester,
  ) async {
    final ads = FakeAds();
    final c = await container(ads: ads);
    c.read(leaveAdProvider)
      ..left()
      ..left();
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(navigatorKey: nav, home: const Text('list')),
      ),
    );
    Route<void> page() => MaterialPageRoute<void>(
      builder: (_) => const LeaveAd(child: Text('ipo')),
    );
    nav.currentState!.push(page()).ignore();
    await tester.pumpAndSettle();
    nav.currentState!
        .pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const Text('news')),
        )
        .ignore();
    await tester.pumpAndSettle();
    expect(ads.shown, 0);

    nav.currentState!.push(page()).ignore();
    await tester.pumpAndSettle();
    expect(ads.shown, 0);
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(ads.shown, 1);
  });

  for (final (name, enabled, flags) in [
    ('ads off in the build', false, {'show_ads': true}),
    ('the server switch missing', true, <String, bool>{}),
    ('the server switch off', true, {'show_ads': false}),
  ]) {
    testWidgets('$name: the slot takes no space', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adSettingsProvider.overrideWithValue(settings(enabled: enabled)),
            configOrFallbackProvider.overrideWithValue(
              AppConfig(featureFlags: flags),
            ),
            sharedPreferencesProvider.overrideWithValue(prefs),
            packageInfoProvider.overrideWithValue(info()),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Center(child: AdSlot(placement: AdPlacement.ipoList)),
          ),
        ),
      );
      expect(tester.getSize(find.byType(AdSlot)), Size.zero);
      expect(find.text('Advertisement'), findsNothing);
    });
  }
}
