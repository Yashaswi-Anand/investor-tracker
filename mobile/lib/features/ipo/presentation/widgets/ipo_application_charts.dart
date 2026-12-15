import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/motion.dart';
import '../../domain/usecases/application_math.dart';

/// Drawings for the application sections: a gauge for allotment odds, a
/// rupee scale for application sizes, a donut for where the money went and
/// bars for demand per category. Each animates in once and holds still when
/// the reader has asked for reduced motion.

/// Runs [builder] from 0 to 1 once, or straight at 1 with reduced motion.
class _Grow extends StatelessWidget {
  const _Grow({required this.builder, this.delay = 0});

  final Widget Function(BuildContext context, double t) builder;
  final double delay;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return builder(context, 1);
    const run = 1100.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: (delay + run).round()),
      curve: Interval(delay / (delay + run), 1, curve: Curves.easeOutCubic),
      builder: (context, t, _) => builder(context, t),
    );
  }
}

/// The colour for a chance level: green when likely, amber, then red.
Color chanceColor(BuildContext context, ChanceLevel level) {
  final market = MarketColors.of(context);
  return switch (level) {
    ChanceLevel.high || ChanceLevel.good => market.up,
    ChanceLevel.low => market.warn,
    ChanceLevel.veryLow => market.down,
  };
}

/// A half-circle gauge filled to the probability of a minimum application
/// being allotted (1 ÷ subscription, capped at 100%), "1 in N" in the middle.
///
/// The arc is on a square-root scale: a straight one makes 1 in 10 and
/// 1 in 200 look identical (both a sliver), which is exactly the
/// difference an applicant wants to see.
class ChanceGauge extends StatelessWidget {
  const ChanceGauge({
    required this.chance,
    required this.label,
    required this.headline,
    required this.word,
    super.key,
    this.delay = 0,
  });

  final AllotmentChance chance;
  final String label;
  final String headline;
  final String word;
  final double delay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = chanceColor(context, chance.level);
    final probability = chance.times <= 1 ? 1.0 : 1 / chance.times;
    final fill = math.sqrt(probability).clamp(0.03, 1.0);
    return Semantics(
      label: '$label: $headline, $word',
      child: ExcludeSemantics(
        child: Column(
          children: [
            _Grow(
              delay: delay,
              builder: (context, t) => SizedBox(
                width: 150,
                height: 86,
                child: CustomPaint(
                  painter: _GaugePainter(
                    fraction: fill * t,
                    color: color,
                    track: theme.colorScheme.surfaceContainerHighest,
                  ),
                  child: Align(
                    alignment: const Alignment(0, 0.95),
                    child: Text(
                      chance.oneIn == null ? '100%' : '1 : ${chance.oneIn}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: color,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(label, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                child: Text(
                  word,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.fraction,
    required this.color,
    required this.track,
  });

  final double fraction;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final radius = math.min(size.width / 2, size.height) - stroke / 2;
    final center = Offset(size.width / 2, size.height - 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(rect, math.pi, math.pi, false, base..color = track)
      ..drawArc(rect, math.pi, math.pi * fraction, false, base..color = color);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fraction != fraction || old.color != color || old.track != track;
}

/// One category's stretch of the rupee scale: its name, the lots that fall
/// in it, and the rupee amount where it ends.
typedef ScaleZone = ({String name, String range, double end});

/// The rupee scale from nothing to past ₹10 lakh, split into the category a
/// bid of that size lands in, each zone labelled with its lot range.
///
/// Four rows, so nothing can collide: zone names, the bar, the rupee
/// boundaries, the lot ranges. Labels are centred on their zone but kept
/// inside the card, because the retail zone is too narrow to hold its own.
class LotZoneScale extends StatelessWidget {
  const LotZoneScale({
    required this.zones,
    required this.ticks,
    required this.top,
    super.key,
  });

  /// Left to right; the last one runs to [top].
  final List<ScaleZone> zones;

  /// Rupee boundaries to mark under the bar, e.g. (200000, '₹2L').
  final List<(double, String)> ticks;

  /// The amount at the right-hand end of the bar.
  final double top;

  @override
  Widget build(BuildContext context) {
    if (zones.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final market = MarketColors.of(context);
    final colors = [market.up, scheme.primary, market.warn];
    final muted = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Semantics(
      label: [for (final z in zones) '${z.name} ${z.range}'].join(', '),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            double x(double amount) => (amount / top).clamp(0, 1) * width;
            final spans = [
              for (final (i, zone) in zones.indexed)
                (
                  start: i == 0 ? 0.0 : x(zones[i - 1].end),
                  end: i == zones.length - 1 ? width : x(zone.end),
                  color: colors[i % colors.length],
                  zone: zone,
                ),
            ];
            // A label of [w] pixels centred on [centre], kept on the card.
            double left(double centre, double w) =>
                (centre - w / 2).clamp(0, math.max(0, width - w)).toDouble();

            Widget row(double height, List<Widget> children) => SizedBox(
              height: height,
              child: Stack(clipBehavior: Clip.none, children: children),
            );

            return _Grow(
              builder: (context, t) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row(18, [
                    for (final span in spans)
                      Positioned(
                        left: left((span.start + span.end) / 2, 84),
                        width: 84,
                        child: Text(
                          span.zone.name,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: span.color,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: SizedBox(
                      height: 14,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: ColoredBox(
                              color: scheme.surfaceContainerHighest,
                            ),
                          ),
                          for (final span in spans)
                            Positioned(
                              left: span.start,
                              width: math.max(
                                0,
                                math.min(span.end, width * t) - span.start,
                              ),
                              top: 0,
                              bottom: 0,
                              child: Padding(
                                // A hairline between zones.
                                padding: const EdgeInsetsDirectional.only(
                                  end: 1.5,
                                ),
                                child: ColoredBox(
                                  color: span.color.withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  row(16, [
                    for (final (amount, text) in ticks)
                      Positioned(
                        left: left(x(amount), 44),
                        width: 44,
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          style: muted,
                        ),
                      ),
                  ]),
                  row(20, [
                    for (final span in spans)
                      Positioned(
                        left: left((span.start + span.end) / 2, 96),
                        width: 96,
                        child: Opacity(
                          opacity: t,
                          child: Text(
                            span.zone.range,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ]),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// One slice of the donut.
typedef DonutSlice = ({String label, double value, Color color});

/// Share of the demand per top-level category, as a donut with a legend.
class DemandDonut extends StatelessWidget {
  const DemandDonut({
    required this.slices,
    required this.centre,
    required this.centreCaption,
    super.key,
  });

  final List<DonutSlice> slices;
  final String centre;
  final String centreCaption;

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<double>(0, (sum, s) => sum + s.value);
    if (total <= 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Semantics(
      label: [
        for (final s in slices)
          '${s.label} ${(s.value / total * 100).toStringAsFixed(0)}%',
      ].join(', '),
      child: ExcludeSemantics(
        child: Row(
          children: [
            _Grow(
              builder: (context, t) => SizedBox.square(
                dimension: 132,
                child: CustomPaint(
                  painter: _DonutPainter(
                    slices: slices,
                    total: total,
                    t: t,
                    gap: theme.colorScheme.surface,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          centre,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          centreCaption,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in slices)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: s.color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.label,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          Text(
                            '${(s.value / total * 100).toStringAsFixed(1)}%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.slices,
    required this.total,
    required this.t,
    required this.gap,
  });

  final List<DonutSlice> slices;
  final double total;
  final double t;
  final Color gap;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 18.0;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - stroke / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    var start = -math.pi / 2;
    final sweepAll = 2 * math.pi * t;
    for (final s in slices) {
      final sweep = sweepAll * s.value / total;
      if (sweep <= 0) continue;
      canvas.drawArc(rect, start, sweep, false, paint..color = s.color);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.t != t || old.slices != slices || old.total != total;
}

/// One row of [DemandBars].
typedef DemandBar = ({
  String label,
  double value,
  String figure,
  String? caption,
  bool nested,
  Color color,
});

/// Horizontal bars of demand per category, longest first by scale.
class DemandBars extends StatelessWidget {
  const DemandBars({required this.rows, super.key});

  final List<DemandBar> rows;

  @override
  Widget build(BuildContext context) {
    final peak = rows.fold<double>(0, (m, r) => math.max(m, r.value));
    if (peak <= 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final muted = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      children: [
        for (final (i, row) in rows.indexed)
          MergeSemantics(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                row.nested ? 14 : 0,
                6,
                0,
                6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: row.nested
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: row.nested
                                ? theme.colorScheme.onSurfaceVariant
                                : null,
                          ),
                        ),
                      ),
                      Text(
                        row.figure,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ExcludeSemantics(
                    child: _Grow(
                      delay: 90.0 * i,
                      builder: (context, t) => Container(
                        height: row.nested ? 6 : 10,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: (row.value / peak).clamp(0.015, 1) * t,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: row.color.withValues(
                                alpha: row.nested ? 0.55 : 1,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (row.caption case final caption?) ...[
                    const SizedBox(height: 3),
                    Text(caption, style: muted),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// "₹1,495 Cr", "₹71.4 Cr", "₹0.85 Cr".
String croreLabel(double value) => value < 1
    ? '₹${value.toStringAsFixed(2)} Cr'
    : Fmt.crore(value, exact: true);
