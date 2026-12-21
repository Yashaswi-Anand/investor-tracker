import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import '../providers/ipo_providers.dart';
import 'ipo_ui.dart';

// The carousel's ground (hot_ipo_slide.dart), so an IPO opened from a
// slide lands on the same colours it was tapped on.
const _ground = BrandColors.heroGround;
const _sky = Color(0xFF52B2D5);
const _mint = Color(0xFF5EE6A8);
const _coral = Color(0xFFFF9A85);

/// The top of an IPO's page: who, when, and the one figure that matters
/// (GMP, or subscription while the site owner hides GMP), over a market
/// line that drifts by. The line is decoration: it draws no data, stands
/// still under reduced motion, and pauses whenever the page is covered.
class IpoDetailHero extends ConsumerWidget {
  const IpoDetailHero({required this.ipo, required this.hideGmp, super.key});

  final Ipo ipo;
  final bool hideGmp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = ref.watch(istTodayProvider);
    final countdown = timelineLabel(l10n, ipo, today)?.text;
    final moving = Motion.ambient(context, ref);
    final gmp = ipo.gmp;
    final falling = !hideGmp && gmp != null && gmp < 0;
    final accent = falling ? _coral : _mint;

    final headlineStyle = text.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.05,
    );

    final (String, Widget, String?)? side = switch (ipo) {
      Ipo(listingPrice: final listed?) => (
        l10n.labelListedAt,
        Text(Fmt.inr(listed)),
        ipo.listingGainPct == null ? null : Fmt.percent(ipo.listingGainPct),
      ),
      _ when !hideGmp => (
        l10n.labelEstListing,
        Text(Fmt.inr(ipo.estimatedListing)),
        null,
      ),
      Ipo(minInvestment: final min?) => (
        l10n.labelMinInvestment,
        Text(Fmt.inr(min)),
        null,
      ),
      _ => null,
    };

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _ground,
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0.95, -1),
                      radius: 1.2,
                      colors: [Color(0x4452B2D5), Color(0x0052B2D5)],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: _MovingMarket(
                      moving: moving,
                      seed: ipo.slug.hashCode,
                      accent: accent,
                      falling: falling,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Board and symbol on the left; the status in the
                    // top-right corner, as on the IPO cards.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _GlassTag(label: boardLabel(l10n, ipo.board)),
                              if (ipo.symbol != null)
                                _GlassTag(label: ipo.symbol!),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        _GlassTag(
                          label: statusLabel(l10n, ipo.status),
                          leading: ipo.status == IpoStatus.open
                              ? PulseDot(color: _mint, moving: moving)
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      header: true,
                      child: Text(
                        '${ipo.name} IPO',
                        style: text.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.event_rounded, size: 15, color: _sky),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            [
                              '${Fmt.date(ipo.openDate, locale: locale, year: true)} – '
                                  '${Fmt.date(ipo.closeDate, locale: locale, year: true)}',
                              ?countdown,
                            ].join('  ·  '),
                            style: text.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: MergeSemantics(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Caption(
                                  hideGmp
                                      ? l10n.labelSubscription
                                      : l10n.labelGmp,
                                ),
                                const SizedBox(height: 4),
                                if (hideGmp)
                                  SubscriptionValue(
                                    ipo: ipo,
                                    style: headlineStyle,
                                    color: _mint,
                                    countUp: true,
                                  )
                                else
                                  GmpValue(
                                    ipo: ipo,
                                    style: headlineStyle,
                                    color: accent,
                                    countUp: true,
                                  ),
                                if (!hideGmp && ipo.gmpUpdatedAt != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.gmpUpdated(
                                      Fmt.stamp(
                                        ipo.gmpUpdatedAt,
                                        locale: locale,
                                      ),
                                    ),
                                    style: text.bodySmall?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (side case (final label, final value, final note))
                          _GlassPanel(label: label, value: value, note: note),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small frosted figure on the right of the headline.
class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.label, required this.value, this.note});

  final String label;
  final Widget value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            _Caption(label),
            const SizedBox(height: 2),
            DefaultTextStyle.merge(
              style: text.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              child: value,
            ),
            if (note != null)
              Text(
                note!,
                style: text.labelSmall?.copyWith(
                  color: _mint,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GlassTag extends StatelessWidget {
  const _GlassTag({required this.label, this.leading});

  final String label;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 6)],
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelMedium?.copyWith(
      color: Colors.white.withValues(alpha: 0.66),
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
    ),
  );
}

/// A market line and its volume bars, scrolling left forever.
class _MovingMarket extends StatefulWidget {
  const _MovingMarket({
    required this.moving,
    required this.seed,
    required this.accent,
    required this.falling,
  });

  final bool moving;
  final int seed;
  final Color accent;
  final bool falling;

  @override
  State<_MovingMarket> createState() => _MovingMarketState();
}

class _MovingMarketState extends State<_MovingMarket>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
    // Where a still picture looks best.
    value: 0.35,
  );
  late List<double> _series = _makeSeries(widget.seed);

  @override
  void initState() {
    super.initState();
    if (widget.moving) unawaited(_controller.repeat());
  }

  @override
  void didUpdateWidget(_MovingMarket old) {
    super.didUpdateWidget(old);
    if (old.seed != widget.seed) _series = _makeSeries(widget.seed);
    if (old.moving != widget.moving) {
      if (widget.moving) {
        unawaited(_controller.repeat());
      } else {
        _controller
          ..stop()
          ..value = 0.35;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// A random walk bent to end where it starts, so the loop has no seam.
  /// Seeded by the IPO, so each one keeps its own skyline.
  static List<double> _makeSeries(int seed) {
    const count = 26;
    final random = math.Random(seed);
    final walk = <double>[0];
    for (var i = 1; i <= count; i++) {
      walk.add(walk.last + (random.nextDouble() - 0.45) * 1.6);
    }
    final drift = walk.last / count;
    final bent = [for (var i = 0; i < count; i++) walk[i] - drift * i];
    final low = bent.reduce(math.min);
    final high = bent.reduce(math.max);
    final span = high - low == 0 ? 1 : high - low;
    return [for (final v in bent) (v - low) / span];
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _MarketPainter(
      scroll: _controller,
      series: _series,
      accent: widget.accent,
      falling: widget.falling,
    ),
  );
}

class _MarketPainter extends CustomPainter {
  _MarketPainter({
    required this.scroll,
    required this.series,
    required this.accent,
    required this.falling,
  }) : super(repaint: scroll);

  final Animation<double> scroll;
  final List<double> series;
  final Color accent;
  final bool falling;

  /// Points across the card at once.
  static const int _visible = 11;

  @override
  void paint(Canvas canvas, Size size) {
    final n = series.length;
    final step = size.width / (_visible - 1);
    final shift = scroll.value * n;
    final whole = shift.floor();
    final frac = shift - whole;

    // The line lives in the lower part of the card, under the headline
    // figure, and leans the way the GMP does.
    final top = size.height * 0.42;
    final bottom = size.height * 0.96;
    double lean(double x) =>
        (falling ? x / size.width : 1 - x / size.width) * size.height * 0.16;

    Offset at(int k, List<double> values, double scale, double lift) {
      final v = values[(k + whole) % n];
      final x = (k - frac) * step;
      final y = bottom - lift - (bottom - top) * scale * v - lean(x);
      return Offset(x, y);
    }

    // Volume bars along the floor.
    final barPaint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    for (var k = -1; k <= _visible + 1; k++) {
      final v = series[(k + whole + 7) % n];
      final x = (k - frac) * step;
      final h = size.height * (0.05 + 0.12 * v);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - step * 0.18, size.height - h, step * 0.36, h),
          const Radius.circular(3),
        ),
        barPaint,
      );
    }

    // An echo behind, offset in time, then the line itself.
    final echo = [for (final v in series) 1 - v];
    _line(
      canvas,
      [for (var k = -1; k <= _visible + 1; k++) at(k, echo, 0.55, 20)],
      Colors.white.withValues(alpha: 0.10),
      1.6,
    );
    final points = [
      for (var k = -1; k <= _visible + 1; k++) at(k, series, 0.8, 0),
    ];
    final path = _smooth(points);
    // Faint on the left, under the headline figure; full on the right.
    Shader fade(double from, double to) => LinearGradient(
      colors: [
        accent.withValues(alpha: from),
        accent.withValues(alpha: to),
      ],
      stops: const [0.15, 0.7],
    ).createShader(Offset.zero & size);
    final fill = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas
      ..drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accent.withValues(alpha: 0.16),
              accent.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTRB(0, top, size.width, size.height)),
      )
      // A soft glow under the stroke.
      ..drawPath(
        path,
        Paint()
          ..shader = fade(0, 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(
        path,
        Paint()
          ..shader = fade(0.06, 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );

    // The "now" marker rides the line at a fixed spot.
    final nowX = size.width * 0.86;
    final nowY = _yAt(path, nowX);
    canvas
      ..drawCircle(
        Offset(nowX, nowY),
        7,
        Paint()..color = accent.withValues(alpha: 0.22),
      )
      ..drawCircle(Offset(nowX, nowY), 3.6, Paint()..color = accent);
  }

  void _line(Canvas canvas, List<Offset> points, Color color, double width) {
    canvas.drawPath(
      _smooth(points),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Through the midpoints, bending at each point: a calm curve, no
  /// overshoot.
  static Path _smooth(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length - 1; i++) {
      final mid = Offset.lerp(points[i], points[i + 1], 0.5)!;
      path.quadraticBezierTo(points[i].dx, points[i].dy, mid.dx, mid.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);
    return path;
  }

  /// Where the drawn curve is at [x]: the path only ever moves right, so
  /// a binary search along its length finds it.
  static double _yAt(Path path, double x) {
    final metric = path.computeMetrics().first;
    var low = 0.0;
    var high = metric.length;
    var y = 0.0;
    for (var i = 0; i < 22; i++) {
      final mid = (low + high) / 2;
      final point = metric.getTangentForOffset(mid)!.position;
      y = point.dy;
      if (point.dx < x) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return y;
  }

  @override
  bool shouldRepaint(_MarketPainter old) =>
      old.series != series || old.accent != accent || old.falling != falling;
}
