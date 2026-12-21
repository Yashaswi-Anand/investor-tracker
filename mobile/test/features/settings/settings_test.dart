import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/constants/storage_keys.dart';
import 'package:investor/core/router/app_router.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/presentation/pages/status_pages.dart';
import 'package:investor/features/settings/presentation/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
  expect(find.byType(SettingsPage), findsOneWidget);
}

ThemeMode _appThemeMode(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

void main() {
  testWidgets('privacy & data offers the privacy policy and terms', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpInvestorApp(tester, config: const AppConfig());
    await _openSettings(tester);

    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Terms & conditions'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('settings-privacy-policy')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('settings-terms')), findsOneWidget);
    // Above the way in to deleting data, in the same card.
    double top(Key key) => tester.getTopLeft(find.byKey(key)).dy;
    expect(
      top(const ValueKey('settings-terms')),
      lessThan(top(const ValueKey('settings-delete-data'))),
    );
  });

  testWidgets('settings show sections, theme choice and the version', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpInvestorApp(tester, config: const AppConfig(), version: '1.2.3');
    await _openSettings(tester);

    expect(find.text('NOTIFICATIONS'), findsOneWidget);
    expect(find.text('APPEARANCE'), findsOneWidget);
    expect(find.text('ABOUT'), findsOneWidget);
    // Appearance first, then notifications, then about.
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('APPEARANCE'), lessThan(top('NOTIFICATIONS')));
    expect(top('NOTIFICATIONS'), lessThan(top('ABOUT')));
    expect(find.text('App version'), findsOneWidget);
    expect(find.textContaining('1.2.3'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    // Kept out of the way: no hint under the theme, no saved note, no id.
    expect(find.textContaining('System follows'), findsNothing);
    expect(find.text('Saved on this phone.'), findsNothing);
    expect(find.text('Device ID (for support)'), findsNothing);
  });

  testWidgets('choosing Dark switches the app and is remembered', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpInvestorApp(tester, config: const AppConfig());
    expect(_appThemeMode(tester), ThemeMode.system);
    await _openSettings(tester);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(_appThemeMode(tester), ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.themeMode), 'dark');

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(_appThemeMode(tester), ThemeMode.light);
  });

  testWidgets('a saved choice applies from launch', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      prefs: {StorageKeys.themeMode: 'dark'},
    );
    expect(_appThemeMode(tester), ThemeMode.dark);
  });

  testWidgets('the old settings address still opens settings', (tester) async {
    await pumpInvestorApp(tester, config: const AppConfig());
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(routerProvider).go('/settings/notifications');
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('the splash shows the brand for its minimum time', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      splashMinDuration: const Duration(milliseconds: 1400),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(SplashView), findsOneWidget);
    // What the app does, as chips; allotment is not offered yet.
    expect(find.text('IPO dates'), findsOneWidget);
    expect(find.text('Price band'), findsOneWidget);
    expect(find.text('Subscription'), findsOneWidget);
    expect(find.textContaining('allotment'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1000));
    // Once faded in, a screen reader hears the tagline, not three chips.
    expect(
      find.bySemanticsLabel(RegExp('IPO dates, price band and subscription')),
      findsOneWidget,
    );
    expect(find.byType(SplashView), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400)); // the cross-fade
    expect(find.byType(SplashView), findsNothing);
    semantics.dispose();
  });

  testWidgets('choosing a language switches the app and is remembered', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpInvestorApp(tester, config: const AppConfig());
    await _openSettings(tester);
    expect(find.text("Phone's language"), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-gu')));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('gu'));
    expect(find.text('ભાષા'), findsWidgets);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.language), 'gu');

    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-system')));
    await tester.pumpAndSettle();
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).locale, isNull);
    expect(prefs.getString(StorageKeys.language), isNull);
  });

  testWidgets('a saved language applies from launch', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      prefs: {StorageKeys.language: 'ta'},
    );
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('ta'));
  });
}
