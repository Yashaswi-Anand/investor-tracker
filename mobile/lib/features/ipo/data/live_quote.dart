import 'package:dio/dio.dart';

import 'models/ipo_model.dart' show readDouble;

/// Where the exchange's trading day stands, as the website reports it.
enum MarketPhase {
  open,
  preOpen,
  before,
  closed,
  weekend;

  static MarketPhase parse(Object? raw) => switch (raw) {
    'open' => open,
    'pre-open' => preOpen,
    'before' => before,
    'weekend' => weekend,
    _ => closed,
  };

  /// Worth asking again in half a minute.
  bool get trading => this == open || this == preOpen;
}

/// One intraday bar. [minute] is the IST minute of the day it starts at.
final class Candle {
  const Candle({
    required this.minute,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
  });

  final int minute;
  final double open;
  final double high;
  final double low;
  final double close;

  /// "09:15".
  String get label =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:'
      '${(minute % 60).toString().padLeft(2, '0')}';
}

/// NSE's last traded price for a listed issue, with today's range and bars.
final class LiveQuote {
  const LiveQuote({
    required this.ltp,
    required this.phase,
    this.change,
    this.pct,
    this.open,
    this.high,
    this.low,
    this.prevClose,
    this.volume,
    this.updatedAt,
    this.stale = false,
    this.candles5m = const [],
    this.candles15m = const [],
  });

  final double ltp;
  final MarketPhase phase;
  final double? change;
  final double? pct;
  final double? open;
  final double? high;
  final double? low;
  final double? prevClose;
  final int? volume;

  /// When NSE stamped the price (UTC).
  final DateTime? updatedAt;

  /// The website could not reach NSE and served the last price it had.
  final bool stale;
  final List<Candle> candles5m;
  final List<Candle> candles15m;

  /// The website's `/api/quote/{symbol}` answer, or null when it has none.
  static LiveQuote? fromJson(Object? json) {
    if (json is! Map<String, dynamic> || json['ok'] != true) return null;
    final ltp = readDouble(json['ltp']);
    if (ltp == null || ltp <= 0) return null;
    final candles = json['candles'];
    List<Candle> bars(String key) =>
        candles is Map<String, dynamic> ? _candles(candles[key]) : const [];
    return LiveQuote(
      ltp: ltp,
      phase: MarketPhase.parse(json['phase']),
      change: readDouble(json['change']),
      pct: readDouble(json['pct']),
      open: readDouble(json['open']),
      high: readDouble(json['high']),
      low: readDouble(json['low']),
      prevClose: readDouble(json['prevClose']),
      volume: readDouble(json['volume'])?.round(),
      updatedAt: json['updatedAt'] is String
          ? DateTime.tryParse(json['updatedAt'] as String)?.toUtc()
          : null,
      stale: json['stale'] == true,
      candles5m: bars('5m'),
      candles15m: bars('15m'),
    );
  }

  static List<Candle> _candles(Object? raw) {
    if (raw is! List<Object?>) return const [];
    return [
      for (final item in raw)
        if (item is Map<String, dynamic>)
          if ((
                readDouble(item['t']),
                readDouble(item['o']),
                readDouble(item['h']),
                readDouble(item['l']),
                readDouble(item['c']),
              )
              case (
                final double t,
                final double o,
                final double h,
                final double l,
                final double c,
              ))
            // t is the IST wall clock encoded as UTC milliseconds.
            Candle(
              minute:
                  DateTime.fromMillisecondsSinceEpoch(
                        t.round(),
                        isUtc: true,
                      ).hour *
                      60 +
                  DateTime.fromMillisecondsSinceEpoch(
                    t.round(),
                    isUtc: true,
                  ).minute,
              open: o,
              high: h,
              low: l,
              close: c,
            ),
    ];
  }
}

/// Asks our own website, never NSE directly: the site caches one answer
/// per symbol for everyone, and the reader's device never meets NSE.
final class LiveQuoteSource {
  const LiveQuoteSource(this._dio);

  final Dio _dio;

  Future<LiveQuote?> fetch(String symbol) async {
    final response = await _dio.get<Object?>(
      '/api/quote/${Uri.encodeComponent(symbol)}',
      options: Options(validateStatus: (status) => status != null),
    );
    return response.statusCode == 200
        ? LiveQuote.fromJson(response.data)
        : null;
  }
}
