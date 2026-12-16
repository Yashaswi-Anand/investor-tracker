import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/utils/calendar_date.dart';
import 'package:investor/features/ipo/data/live_quote.dart';
import 'package:investor/features/ipo/data/models/ipo_mapper.dart';
import 'package:investor/features/ipo/data/models/ipo_model.dart';

void main() {
  test('a website quote parses, candles on the IST clock', () {
    final quote = LiveQuote.fromJson({
      'ok': true,
      'ltp': 311,
      'change': -14,
      'pct': -4.31,
      'open': 325,
      'high': 348,
      'low': 308.75,
      'prevClose': 351,
      'volume': 5821490,
      'updatedAt': '2026-12-16T10:30:00.000Z',
      'phase': 'open',
      'stale': true,
      'candles': {
        '5m': [
          // 09:15 IST written as UTC, as NSE sends it.
          {
            't': DateTime.utc(2026, 12, 16, 9, 15).millisecondsSinceEpoch,
            'o': 325,
            'h': 330,
            'l': 324,
            'c': 329,
            'n': 6,
          },
          {'t': 'bad', 'o': 1, 'h': 1, 'l': 1, 'c': 1},
        ],
      },
    })!;
    expect(quote.ltp, 311);
    expect(quote.phase, MarketPhase.open);
    expect(quote.phase.trading, isTrue);
    expect(quote.low, 308.75);
    expect(quote.volume, 5821490);
    expect(quote.stale, isTrue);
    expect(quote.updatedAt, DateTime.utc(2026, 12, 16, 10, 30));
    expect(quote.candles5m, hasLength(1));
    expect(quote.candles5m.single.label, '09:15');
    expect(quote.candles15m, isEmpty);
  });

  test('no quote when the website has none', () {
    expect(LiveQuote.fromJson({'ok': false, 'reason': 'not-listed'}), isNull);
    expect(LiveQuote.fromJson({'ok': true, 'ltp': null}), isNull);
    expect(LiveQuote.fromJson('nope'), isNull);
    expect(MarketPhase.parse('weekend').trading, isFalse);
    expect(MarketPhase.parse('???'), MarketPhase.closed);
  });

  test('stored daily prices come through sorted, broken bars dropped', () {
    final ipo = const IpoModel(
      slug: 'x',
      name: 'X Ltd',
      details: {
        'prices': [
          {'d': '2026-12-17', 'o': 330, 'h': 340, 'l': 320, 'c': 335},
          {'d': '2026-12-16', 'c': 325},
          {'d': 'nope', 'c': 1},
          {'d': '2026-12-18'},
        ],
      },
    ).toEntity();
    final prices = ipo.details.prices;
    expect(prices.map((p) => p.date), [
      const CalendarDate(2026, 12, 16),
      const CalendarDate(2026, 12, 17),
    ]);
    expect(prices.first.open, 325);
    expect(prices.first.high, 325);
    expect(prices.last.high, 340);
  });
}
