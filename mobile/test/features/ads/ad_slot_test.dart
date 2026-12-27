import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/ads/ad_rules.dart';
import 'package:investor/features/ads/ad_slot.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/presentation/providers/app_config_providers.dart';
import 'package:investor/l10n/gen/app_localizations.dart';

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

  for (final (name, enabled, flags) in [
    ('ads off in the build', false, {'show_ads': true}),
    ('the server switch missing', true, <String, bool>{}),
    ('the server switch off', true, {'show_ads': false}),
  ]) {
    testWidgets('$name: the slot takes no space', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adSettingsProvider.overrideWithValue(settings(enabled: enabled)),
            configOrFallbackProvider.overrideWithValue(
              AppConfig(featureFlags: flags),
            ),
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
