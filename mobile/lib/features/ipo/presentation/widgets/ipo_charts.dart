import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/gmp_series.dart';

/// GMP, one point per day, with a zero line when the series crosses it.
///
/// Screen readers get one sentence — first, last, how many days — rather
/// than a walk through points; the table under the chart has the rest.
class GmpLineChart extends StatelessWidget {
  const GmpLineChart({required this.days, super.key, this.height = 180});

  final List<DailyGmp> days;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final line = theme.colorScheme.primary;
    return Semantics(
      label: l10n.gmpChartLabel(
        days.length,
        Fmt.number(days.first.gmp),
        Fmt.number(days.last.gmp),
      ),
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _GmpPainter(
              values: [for (final day in days) day.gmp],
              firstLabel: Fmt.date(days.first.date, locale: locale),
              lastLabel: Fmt.date(days.last.date, locale: locale),
              line: line,
              grid: theme.colorScheme.outlineVariant,
              text: theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              strong: theme.textTheme.labelMedium!.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GmpPainter extends CustomPainter {
  _GmpPainter({
    required this.values,
    required this.firstLabel,
    required this.lastLabel,
    required this.line,
    required this.grid,
    required this.text,
    required this.strong,
  });

  final List<double> values;
  final String firstLabel;
  final String lastLabel;
  final Color line;
  final Color grid;
  final TextStyle text;
  final TextStyle strong;

  static const double _left = 44;
  static const double _right = 12;
  static const double _top = 22;
  static const double _bottom = 22;

  @override
  void paint(Canvas canvas, Size size) {
    // Scaled to include zero when the series is near it, so a slide from
    // +₹5 to −₹2 reads as crossing the line it crosses.
    var low = values.reduce(math.min);
    var high = values.reduce(math.max);
    if (low > 0 && low < high * 0.5) low = 0;
    if (high < 0) high = 0;
    if (high == low) {
      high += 1;
      low -= 1;
    }
    final plot = Rect.fromLTRB(
      _left,
      _top,
      size.width - _right,
      size.height - _bottom,
    );
    double y(double v) => plot.bottom - plot.height * (v - low) / (high - low);
    double x(int i) => values.length == 1
        ? plot.center.dx
        : plot.left + plot.width * i / (values.length - 1);

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final v in [low, (low + high) / 2, high]) {
      canvas.drawLine(
        Offset(plot.left, y(v)),
        Offset(plot.right, y(v)),
        gridPaint,
      );
      _label(
        canvas,
        '₹${Fmt.number(v.roundToDouble())}',
        Offset(0, y(v) - 7),
        text,
        width: _left - 6,
        align: TextAlign.right,
      );
    }
    if (low < 0 && high > 0) {
      canvas.drawLine(
        Offset(plot.left, y(0)),
        Offset(plot.right, y(0)),
        gridPaint..strokeWidth = 1.6,
      );
    }

    final path = Path()..moveTo(x(0), y(values.first));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(x(i), y(values[i]));
    }
    final fill = Path.from(path)
      ..lineTo(x(values.length - 1), plot.bottom)
      ..lineTo(x(0), plot.bottom)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [line.withValues(alpha: 0.22), line.withValues(alpha: 0)],
        ).createShader(plot),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final end = Offset(x(values.length - 1), y(values.last));
    canvas
      ..drawCircle(end, 5, Paint()..color = line)
      ..drawCircle(end, 2.2, Paint()..color = Colors.white);
    _label(
      canvas,
      '₹${Fmt.number(values.last)}',
      Offset(end.dx - 80, end.dy - 22),
      strong,
      width: 80,
      align: TextAlign.right,
    );

    _label(
      canvas,
      firstLabel,
      Offset(plot.left, plot.bottom + 6),
      text,
      width: 80,
    );
    _label(
      canvas,
      lastLabel,
      Offset(plot.right - 80, plot.bottom + 6),
      text,
      width: 80,
      align: TextAlign.right,
    );
  }

  void _label(
    Canvas canvas,
    String value,
    Offset at,
    TextStyle style, {
    required double width,
    TextAlign align = TextAlign.left,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: style),
      textAlign: align,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(minWidth: width, maxWidth: width);
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(_GmpPainter old) =>
      old.values != values || old.line != line || old.grid != grid;
}

/// One subscription category as a bar, scaled against the most subscribed.
class SubscriptionBars extends StatelessWidget {
  const SubscriptionBars({required this.ipo, super.key});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      (l10n.catQib, ipo.subscriptionQib),
      (l10n.catNii, ipo.subscriptionNii),
      (l10n.catRetail, ipo.subscriptionRetail),
      (l10n.catEmployee, ipo.subscriptionEmployee),
      (l10n.catTotal, ipo.subscriptionTotal),
    ].where((row) => row.$2 != null).toList();
    final peak = rows.map((row) => row.$2!).fold<double>(1, math.max);
    return Column(
      children: [
        for (final (label, value) in rows)
          _Bar(
            label: label,
            value: value!,
            fraction: value / peak,
            emphasised: label == l10n.catTotal,
          ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.emphasised,
  });

  final String label;
  final double value;
  final double fraction;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 84,
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: emphasised ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              child: ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: fraction.clamp(0.02, 1),
                    minHeight: 10,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: emphasised ? scheme.primary : scheme.secondary,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 76,
              child: Text(
                Fmt.times(value),
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Audited figures as bars per year, one metric at a time.
///
/// Scaled from zero: starting the axis part-way up makes a 5% rise look
/// like a doubling.
class FinancialsView extends StatefulWidget {
  const FinancialsView({required this.financials, super.key});

  final Financials financials;

  @override
  State<FinancialsView> createState() => _FinancialsViewState();
}

class _FinancialsViewState extends State<FinancialsView> {
  static const List<String> _order = [
    'revenue',
    'profit',
    'ebitda',
    'net_worth',
    'assets',
    'borrowing',
  ];

  String? _active;

  String _label(AppLocalizations l10n, String key) => switch (key) {
    'revenue' => l10n.finRevenue,
    'profit' => l10n.finProfit,
    'ebitda' => l10n.finEbitda,
    'net_worth' => l10n.finNetWorth,
    'assets' => l10n.finAssets,
    'borrowing' => l10n.finBorrowing,
    _ => key,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final market = MarketColors.of(context);
    final rows = widget.financials.rows;
    final keys = [
      for (final key in _order)
        if (rows.containsKey(key)) key,
    ];
    if (keys.isEmpty) return const SizedBox.shrink();
    final active = keys.contains(_active) ? _active! : keys.first;

    // Published newest first; a chart reads left to right through time.
    final periods = widget.financials.periods.reversed.toList();
    final values = rows[active]!.reversed.toList();
    final peak = values
        .whereType<double>()
        .map((v) => v.abs())
        .fold<double>(1, math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final key in keys)
              ChoiceChip(
                label: Text(_label(l10n, key)),
                selected: key == active,
                onSelected: (_) => setState(() => _active = key),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 170,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < periods.length; i++)
                Expanded(
                  child: MergeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            values[i] == null
                                ? Fmt.dash
                                : Fmt.number(values[i]),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: values[i] == null
                                ? 0
                                : 110 * values[i]!.abs() / peak,
                            decoration: BoxDecoration(
                              color: (values[i] ?? 0) < 0
                                  ? market.down
                                  : theme.colorScheme.primary,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _shortPeriod(periods[i]),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.finUnit,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// "31 Mar 2026" → "FY26"; anything else as published.
  static String _shortPeriod(String period) {
    final match = RegExp(r'31\s+Mar\w*\s+(\d{4})').firstMatch(period);
    return match == null ? period : 'FY${match[1]!.substring(2)}';
  }
}
