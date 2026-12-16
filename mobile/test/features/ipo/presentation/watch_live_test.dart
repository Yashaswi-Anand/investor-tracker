import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/utils/calendar_date.dart';
import 'package:investor/features/ipo/data/live_quote.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/presentation/providers/ipo_providers.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_watch_live.dart';
import 'package:investor/l10n/gen/app_localizations.dart';

const listed = Ipo(
  slug: 'veritas-finance-limited',
  name: 'Veritas Finance Limited',
  status: IpoStatus.listed,
  symbol: 'VERITASFIN',
  priceBandHigh: 280,
  details: IpoDetails(
    prices: [
      PriceBar(
        date: CalendarDate(2026, 12, 15),
        open: 340,
        high: 360,
        low: 330,
        close: 351,
      ),
      PriceBar(
        date: CalendarDate(2026, 12, 16),
        open: 325,
        high: 348,
        low: 308.75,
        close: 311,
      ),
    ],
  ),
);

Candle _bar(int minute, double close) => Candle(
  minute: minute,
  open: close - 1,
  high: close + 2,
  low: close - 3,
  close: close,
);

Future<void> _pump(WidgetTester tester, LiveQuote? quote) async {
  tester.view.physicalSize = const Size(1080, 3000);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        liveQuoteProvider('VERITASFIN').overrideWith((ref) async => quote),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: WatchLiveCard(ipo: listed)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('shown only for listed issues with a symbol', () {
    expect(WatchLiveCard.shows(listed), isTrue);
    expect(
      WatchLiveCard.shows(
        const Ipo(slug: 'a', name: 'A', status: IpoStatus.listed),
      ),
      isFalse,
    );
    expect(
      WatchLiveCard.shows(
        const Ipo(slug: 'b', name: 'B', status: IpoStatus.open, symbol: 'B'),
      ),
      isFalse,
    );
  });

  testWidgets('a live quote shows price, change, range and chart', (
    tester,
  ) async {
    await _pump(
      tester,
      LiveQuote(
        ltp: 311,
        phase: MarketPhase.open,
        change: -14,
        pct: -4.31,
        open: 325,
        high: 348,
        low: 308.75,
        prevClose: 325,
        volume: 5821490,
        updatedAt: DateTime.utc(2026, 12, 16, 10),
        candles5m: [_bar(555, 325), _bar(560, 320), _bar(565, 311)],
      ),
    );
    expect(find.text('Watch live'), findsOneWidget);
    expect(find.text('Live'), findsOneWidget);
    expect(find.byKey(const ValueKey('live-ltp')), findsOneWidget);
    expect(find.text('₹311'), findsWidgets);
    expect(find.textContaining('−₹14'), findsOneWidget);
    expect(find.text('+11.1% vs issue price ₹280'), findsOneWidget);
    expect(find.text('5,821,490'.replaceAll(',', '')), findsNothing);
    expect(find.text('58,21,490'), findsOneWidget);
    // Highs and lows since listing take in every stored day.
    expect(find.text('High since listing'), findsOneWidget);
    expect(find.text('₹360'), findsOneWidget);
    expect(find.text('₹308.75'), findsWidgets);

    // Daily candles are one tap away.
    await tester.tap(find.byKey(const ValueKey('live-range-daily')));
    await tester.pumpAndSettle();
    final chip = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('live-range-daily')),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('without a quote the stored days still show', (tester) async {
    await _pump(tester, null);
    expect(find.text('Watch live'), findsOneWidget);
    expect(find.text('₹311'), findsWidgets);
    final fiveMin = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('live-range-m5')),
    );
    expect(fiveMin.onSelected, isNull);
    final daily = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('live-range-daily')),
    );
    expect(daily.selected, isTrue);
  });
}
