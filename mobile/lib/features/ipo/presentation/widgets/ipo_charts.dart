import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/arrow_scroller.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/gmp_series.dart';

/// GMP, one point per day, with a zero line when the series crosses it.
/// The line draws itself in from the left when first shown; with [pulse],
/// its latest point then keeps breathing, like a live ticker.
///
/// Screen readers get one sentence — first, last, how many days — rather
/// than a walk through points; the table under the chart has the rest.
class GmpLineChart extends StatefulWidget {
  const GmpLineChart({
    required this.days,
    super.key,
    this.height = 180,
    this.pulse = false,
  });

  final List<DailyGmp> days;
  final double height;
  final bool pulse;

  @override
  State<GmpLineChart> createState() => _GmpLineChartState();
}

class _GmpLineChartState extends State<GmpLineChart>
    with TickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final Animation<double> _drawn = CurvedAnimation(
    parent: _draw,
    curve: Curves.easeInOutCubic,
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  bool _started = false;
  ValueListenable<bool>? _seen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    if (Motion.reduced(context)) {
      _started = true;
      _draw.value = 1;
      return;
    }
    // Drawn when its card scrolls into view, not when the page is built.
    final seen = RevealOnScroll.of(context);
    if (!identical(seen, _seen)) {
      _seen?.removeListener(_maybeStart);
      _seen = seen..addListener(_maybeStart);
    }
    _maybeStart();
  }

  void _maybeStart() {
    if (_started || !mounted || !(_seen?.value ?? true)) return;
    _started = true;
    _seen?.removeListener(_maybeStart);
    unawaited(
      _draw.forward().then((_) {
        if (mounted && widget.pulse) unawaited(_pulse.repeat());
      }),
    );
  }

  @override
  void didUpdateWidget(GmpLineChart old) {
    super.didUpdateWidget(old);
    if (old.pulse == widget.pulse) return;
    if (widget.pulse && _draw.isCompleted && !Motion.reduced(context)) {
      unawaited(_pulse.repeat());
    } else if (!widget.pulse) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _seen?.removeListener(_maybeStart);
    _draw.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    final height = widget.height;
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
              drawn: _drawn,
              pulse: _pulse,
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
    required this.drawn,
    required this.pulse,
    required this.values,
    required this.firstLabel,
    required this.lastLabel,
    required this.line,
    required this.grid,
    required this.text,
    required this.strong,
  }) : super(repaint: Listenable.merge([drawn, pulse]));

  /// How much of the line is drawn, 0 to 1.
  final Animation<double> drawn;

  /// The live ring's phase, 0 to 1; 0 when still.
  final Animation<double> pulse;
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

    // Drawn up to a moving tip: whole segments, then part of the next.
    final progress = drawn.value;
    final reach = progress * (values.length - 1);
    final path = Path()..moveTo(x(0), y(values.first));
    var tip = Offset(x(0), y(values.first));
    for (var i = 1; i < values.length; i++) {
      if (i <= reach) {
        tip = Offset(x(i), y(values[i]));
      } else {
        final part = reach - (i - 1);
        if (part <= 0) break;
        tip = Offset.lerp(tip, Offset(x(i), y(values[i])), part)!;
        path.lineTo(tip.dx, tip.dy);
        break;
      }
      path.lineTo(tip.dx, tip.dy);
    }
    final fill = Path.from(path)
      ..lineTo(tip.dx, plot.bottom)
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

    final end = tip;
    final ring = pulse.value;
    if (ring > 0) {
      canvas.drawCircle(
        end,
        5 + 11 * ring,
        Paint()..color = line.withValues(alpha: 0.35 * (1 - ring)),
      );
    }
    canvas
      ..drawCircle(end, 5, Paint()..color = line)
      ..drawCircle(end, 2.2, Paint()..color = Colors.white);
    // The latest figure fades in as the line arrives at it.
    final labelAlpha = ((progress - 0.8) / 0.2).clamp(0.0, 1.0);
    if (labelAlpha > 0) {
      _label(
        canvas,
        '₹${Fmt.number(values.last)}',
        Offset(end.dx - 80, end.dy - 22),
        strong.copyWith(
          color: strong.color!.withValues(alpha: strong.color!.a * labelAlpha),
        ),
        width: 80,
        align: TextAlign.right,
      );
    }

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
      old.values != values ||
      old.line != line ||
      old.grid != grid ||
      old.drawn != drawn ||
      old.pulse != pulse;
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
        for (final (index, (label, value)) in rows.indexed)
          _Bar(
            label: label,
            value: value!,
            fraction: value / peak,
            emphasised: label == l10n.catTotal,
            index: index,
          ),
      ],
    );
  }
}

/// One category: the bar fills from the left and its figure counts up,
/// each row a beat after the one above.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.emphasised,
    required this.index,
  });

  final String label;
  final double value;
  final double fraction;
  final bool emphasised;
  final int index;

  @override
  Widget build(BuildContext context) {
    return GrowIn(delay: 120.0 * index, run: 1000, builder: _row);
  }

  Widget _row(BuildContext context, double t) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fill = emphasised
        ? [
            scheme.primary,
            Color.lerp(scheme.primary, const Color(0xFF5EE6A8), 0.55)!,
          ]
        : [
            scheme.secondary,
            Color.lerp(scheme.secondary, scheme.primary, 0.4)!,
          ];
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
                child: Container(
                  height: emphasised ? 12 : 10,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: fraction.clamp(0.02, 1) * t,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient: LinearGradient(colors: fill),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 76,
              child: Text(
                // The last frame shows the exact figure.
                Fmt.times(t == 1 ? value : value * t),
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

  static IconData _icon(String key) => switch (key) {
    'revenue' => Icons.trending_up_rounded,
    'profit' => Icons.savings_rounded,
    'ebitda' => Icons.insights_rounded,
    'net_worth' => Icons.account_balance_rounded,
    'assets' => Icons.inventory_2_rounded,
    'borrowing' => Icons.credit_card_rounded,
    _ => Icons.bar_chart_rounded,
  };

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
        _MetricPicker(
          options: [
            for (final key in keys) (key, _label(l10n, key), _icon(key)),
          ],
          active: active,
          onSelect: (key) => setState(() => _active = key),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<bool>(
          valueListenable: RevealOnScroll.of(context),
          builder: (context, seen, _) => SizedBox(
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
                            // Rises from the baseline when the card comes
                            // into view, and to its new height when the
                            // metric changes.
                            AnimatedContainer(
                              duration: Motion.reduced(context)
                                  ? Duration.zero
                                  : Duration(milliseconds: 650 + 90 * i),
                              curve: Curves.easeOutCubic,
                              height: values[i] == null || !seen
                                  ? 0
                                  : 110 * values[i]!.abs() / peak,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: (values[i] ?? 0) < 0
                                      ? [
                                          market.down,
                                          market.down.withValues(alpha: 0.7),
                                        ]
                                      : [
                                          theme.colorScheme.primary,
                                          Color.lerp(
                                            theme.colorScheme.primary,
                                            const Color(0xFF52B2D5),
                                            0.6,
                                          )!,
                                        ],
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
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

/// The financial metrics as a scrolling track of pills; the chosen one
/// fills with the brand gradient and lifts, the rest stay quiet. Arrows
/// at the ends say there is more (see [ArrowScroller]).
class _MetricPicker extends StatelessWidget {
  const _MetricPicker({
    required this.options,
    required this.active,
    required this.onSelect,
  });

  final List<(String, String, IconData)> options;
  final String active;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = Motion.reduced(context) ? Duration.zero : Motion.medium;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: ArrowScroller(
        child: Row(
          children: [
            for (final (key, label, icon) in options)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: RevealWhenSelected(
                  selected: key == active,
                  child: Semantics(
                    button: true,
                    selected: key == active,
                    child: Pressable(
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => onSelect(key),
                          child: AnimatedContainer(
                            duration: duration,
                            curve: Motion.enter,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: key == active
                                  ? LinearGradient(
                                      colors: [
                                        scheme.primary,
                                        Color.lerp(
                                          scheme.primary,
                                          const Color(0xFF52B2D5),
                                          0.55,
                                        )!,
                                      ],
                                    )
                                  : null,
                              boxShadow: key == active
                                  ? [
                                      BoxShadow(
                                        color: scheme.primary.withValues(
                                          alpha: 0.35,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  icon,
                                  size: 16,
                                  color: key == active
                                      ? Colors.white
                                      : scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                AnimatedDefaultTextStyle(
                                  duration: duration,
                                  style: theme.textTheme.labelLarge!.copyWith(
                                    color: key == active
                                        ? Colors.white
                                        : scheme.onSurfaceVariant,
                                    fontWeight: key == active
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                  child: Text(label),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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
