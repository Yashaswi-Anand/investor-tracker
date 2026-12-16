import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../data/live_quote.dart';
import '../../domain/entities/ipo.dart';
import '../providers/ipo_providers.dart';
import 'ipo_ui.dart';

enum _Range { m5, m15, daily }

/// A listed issue's price: NSE's last trade (through our website), today's
/// range, and candles for the session or for every day since listing.
class WatchLiveCard extends ConsumerStatefulWidget {
  const WatchLiveCard({required this.ipo, super.key});

  final Ipo ipo;

  /// Listed, with a symbol to ask for.
  static bool shows(Ipo ipo) =>
      ipo.status == IpoStatus.listed && (ipo.symbol?.isNotEmpty ?? false);

  @override
  ConsumerState<WatchLiveCard> createState() => _WatchLiveCardState();
}

class _WatchLiveCardState extends ConsumerState<WatchLiveCard> {
  _Range? _range;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final market = MarketColors.of(context);
    final ipo = widget.ipo;
    final async = ref.watch(liveQuoteProvider(ipo.symbol!));
    final quote = async.value;
    final daily = ipo.details.prices;

    if (quote == null && async.isLoading) {
      return SectionCard(
        title: l10n.liveTitle,
        child: const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final dailyCandles = [
      for (final (i, bar) in daily.indexed)
        Candle(
          minute: i,
          open: bar.open,
          high: bar.high,
          low: bar.low,
          close: bar.close,
        ),
    ];
    final ranges = <_Range, List<Candle>>{
      _Range.m5: quote?.candles5m ?? const [],
      _Range.m15: quote?.candles15m ?? const [],
      _Range.daily: dailyCandles,
    };
    final range =
        _range ??
        ranges.entries
            .firstWhere(
              (e) => e.value.length >= 2,
              orElse: () => ranges.entries.first,
            )
            .key;
    final candles = ranges[range]!;

    final ltp = quote?.ltp ?? (daily.isEmpty ? null : daily.last.close);
    if (ltp == null) {
      return SectionCard(
        title: l10n.liveTitle,
        child: Text(
          l10n.liveUnavailable,
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }

    Color tone(num? value) => value == null || value == 0
        ? theme.colorScheme.onSurfaceVariant
        : value > 0
        ? market.up
        : market.down;

    final issue = ipo.priceBandHigh;
    final vsIssue = issue == null || issue <= 0
        ? null
        : (ltp / issue - 1) * 100;
    final highs = [...daily.map((b) => b.high), ?quote?.high];
    final lows = [...daily.map((b) => b.low), ?quote?.low];
    final locale = Localizations.localeOf(context).toLanguageTag();

    return SectionCard(
      title: l10n.liveTitle,
      trailing: quote == null ? null : _PhaseChip(phase: quote.phase),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(
                Fmt.inr(ltp),
                key: const ValueKey('live-ltp'),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (quote?.change case final change?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${Fmt.delta(change) ?? '₹0'}  (${Fmt.percent(quote!.pct)})',
                    style: TextStyle(
                      color: tone(change),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (vsIssue != null) ...[
            const SizedBox(height: 2),
            Text(
              l10n.liveVsIssue(Fmt.percent(vsIssue), Fmt.inr(issue)),
              style: TextStyle(
                color: tone(vsIssue),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final (r, label) in [
                (_Range.m5, l10n.liveRange5m),
                (_Range.m15, l10n.liveRange15m),
                (_Range.daily, l10n.liveRangeDaily),
              ])
                ChoiceChip(
                  key: ValueKey('live-range-${r.name}'),
                  label: Text(label),
                  selected: r == range,
                  onSelected: ranges[r]!.length < 2
                      ? null
                      : (_) => setState(() => _range = r),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (candles.length < 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                l10n.liveNoChart,
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            Semantics(
              label: '${l10n.liveTitle}, ${Fmt.inr(ltp)}',
              child: SizedBox(
                height: 180,
                child: CustomPaint(
                  painter: _CandlePainter(
                    candles: candles,
                    up: market.up,
                    down: market.down,
                    grid: theme.colorScheme.outlineVariant,
                    text: theme.textTheme.labelSmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    reference: range == _Range.daily ? issue : quote?.prevClose,
                    firstLabel: range == _Range.daily
                        ? Fmt.date(daily.first.date, locale: locale)
                        : candles.first.label,
                    lastLabel: range == _Range.daily
                        ? Fmt.date(daily.last.date, locale: locale)
                        : candles.last.label,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          _Stats(
            rows: [
              if (quote != null) ...[
                (l10n.liveOpen, Fmt.inr(quote.open)),
                (l10n.livePrevClose, Fmt.inr(quote.prevClose)),
                (l10n.liveHigh, Fmt.inr(quote.high)),
                (l10n.liveLow, Fmt.inr(quote.low)),
                (l10n.liveVolume, Fmt.number(quote.volume)),
              ],
              if (highs.isNotEmpty)
                (l10n.liveListingHigh, Fmt.inr(highs.reduce(math.max))),
              if (lows.isNotEmpty)
                (l10n.liveListingLow, Fmt.inr(lows.reduce(math.min))),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            [
              if (quote?.updatedAt case final at?)
                quote!.stale
                    ? l10n.liveStale(Fmt.stamp(at, locale: locale))
                    : l10n.liveUpdated(Fmt.stamp(at, locale: locale)),
              l10n.liveFoot,
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({required this.phase});

  final MarketPhase phase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final market = MarketColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final live = phase == MarketPhase.open;
    final color = live ? market.up : scheme.onSurfaceVariant;
    final label = switch (phase) {
      MarketPhase.open => l10n.livePhaseOpen,
      MarketPhase.preOpen => l10n.livePhasePreOpen,
      MarketPhase.before => l10n.livePhaseBefore,
      MarketPhase.closed => l10n.livePhaseClosed,
      MarketPhase.weekend => l10n.livePhaseWeekend,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            for (final (label, value) in rows)
              SizedBox(
                width: width,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      value,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Candles, scaled to their own range, with a dashed reference line (the
/// previous close intraday, the issue price daily) when it is in view.
class _CandlePainter extends CustomPainter {
  _CandlePainter({
    required this.candles,
    required this.up,
    required this.down,
    required this.grid,
    required this.text,
    required this.firstLabel,
    required this.lastLabel,
    this.reference,
  });

  final List<Candle> candles;
  final Color up;
  final Color down;
  final Color grid;
  final TextStyle text;
  final String firstLabel;
  final String lastLabel;
  final double? reference;

  static const double _labelGap = 18;
  static const double _axis = 52;

  TextPainter _label(String value) =>
      TextPainter(
          text: TextSpan(text: value, style: text),
          maxLines: 1,
        )
        ..textDirection = TextDirection.ltr
        ..layout();

  @override
  void paint(Canvas canvas, Size size) {
    var hi = candles.map((c) => c.high).reduce(math.max);
    var lo = candles.map((c) => c.low).reduce(math.min);
    final ref = reference;
    final showRef = ref != null && ref >= lo * 0.97 && ref <= hi * 1.03;
    if (showRef) {
      hi = math.max(hi, ref);
      lo = math.min(lo, ref);
    }
    if (hi == lo) {
      hi += 1;
      lo -= 1;
    }
    final chart = Rect.fromLTWH(
      0,
      4,
      size.width - _axis,
      size.height - _labelGap - 8,
    );
    double y(double price) =>
        chart.bottom - (price - lo) / (hi - lo) * chart.height;

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final price in [hi, lo]) {
      canvas.drawLine(
        Offset(0, y(price)),
        Offset(chart.right, y(price)),
        gridPaint,
      );
      final label = _label(Fmt.inr(price));
      label.paint(canvas, Offset(chart.right + 6, y(price) - label.height / 2));
    }
    if (showRef) {
      final dash = Paint()
        ..color = text.color!.withValues(alpha: 0.7)
        ..strokeWidth = 1;
      for (var x = 0.0; x < chart.right; x += 8) {
        canvas.drawLine(
          Offset(x, y(ref)),
          Offset(math.min(x + 4, chart.right), y(ref)),
          dash,
        );
      }
    }

    final step = chart.width / candles.length;
    final body = math.max(1.5, math.min(10, step * 0.62));
    for (final (i, c) in candles.indexed) {
      final x = chart.left + step * (i + 0.5);
      final paint = Paint()
        ..color = c.close >= c.open ? up : down
        ..strokeWidth = math.max(1, body / 5);
      canvas.drawLine(Offset(x, y(c.high)), Offset(x, y(c.low)), paint);
      final top = y(math.max(c.open, c.close));
      final bottom = y(math.min(c.open, c.close));
      canvas.drawRect(
        Rect.fromLTRB(
          x - body / 2,
          top,
          x + body / 2,
          math.max(bottom, top + 1),
        ),
        paint,
      );
    }

    final first = _label(firstLabel);
    first.paint(canvas, Offset(0, size.height - first.height));
    final last = _label(lastLabel);
    last.paint(
      canvas,
      Offset(chart.right - last.width, size.height - last.height),
    );
  }

  @override
  bool shouldRepaint(_CandlePainter old) =>
      old.candles != candles || old.up != up || old.reference != reference;
}
