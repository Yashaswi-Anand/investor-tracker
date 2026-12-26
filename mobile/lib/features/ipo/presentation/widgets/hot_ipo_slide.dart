import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../app_config/presentation/widgets/banner_carousel.dart';
import '../../domain/entities/ipo.dart';
import 'ipo_ui.dart';

/// The deep teal of the logo tile, top-left to bottom-right.
const _ground = BrandColors.heroGround;
const _sky = Color(0xFF52B2D5);

/// A gain on the teal ground: brighter than the list's green, which is
/// tuned for white and near-black surfaces.
const _mint = Color(0xFF5EE6A8);
const _amber = Color(0xFFFFC56B);

/// One high-GMP issue as a carousel slide for Home — or, while the site
/// owner has GMP hidden ([hideGmp]), one open or upcoming issue.
CarouselSlide hotIpoSlide(
  BuildContext context,
  Ipo ipo,
  CalendarDate today, {
  bool hideGmp = false,
}) {
  final l10n = AppLocalizations.of(context);
  final countdown = timelineLabel(l10n, ipo, today)?.text;
  final percent = ipo.gmpPercent;
  return CarouselSlide(
    id: 'hot-${ipo.slug}',
    title: [
      ipo.displayName,
      statusLabel(l10n, ipo.status),
      if (hideGmp) ...[
        if (_hasFigure(ipo))
          '${l10n.labelSubscription} ${Fmt.times(ipo.subscriptionTotal)}',
      ] else
        '${l10n.labelGmp} ${Fmt.inr(ipo.gmp)}'
            '${percent == null ? '' : ' (${Fmt.percent(percent)})'}',
      ?countdown,
    ].join(', '),
    onTap: () => context.push(RoutePaths.ipoDetail(ipo.slug)),
    child: HotIpoCard(ipo: ipo, countdown: countdown, hideGmp: hideGmp),
  );
}

/// Bidding has not started on an upcoming issue, and an open one may have no
/// figure yet: neither has a subscription to show.
bool _hasFigure(Ipo ipo) =>
    ipo.status == IpoStatus.open && ipo.subscriptionTotal != null;

class HotIpoCard extends StatelessWidget {
  const HotIpoCard({
    required this.ipo,
    this.countdown,
    this.hideGmp = false,
    super.key,
  });

  final Ipo ipo;
  final String? countdown;

  /// Showing subscription, where there is one, instead of GMP.
  final bool hideGmp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final percent = ipo.gmpPercent;
    // Only an issue with bids on it is "rated"; any other says its status.
    final rated = _hasFigure(ipo) && ipo.subscriptionTotal! > 0;
    final dates = ipo.openDate == null
        ? null
        : '${Fmt.date(ipo.openDate)} – ${Fmt.date(ipo.closeDate)}';

    // The slide has a fixed height; very large text would spill out of it.
    // On small phones (under 360dp) the slide is shorter still, so there
    // the text keeps its normal size.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: MediaQuery.sizeOf(context).width < 360 ? 1.0 : 1.15,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _ground,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Light falling from the top right, where the candles rise.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.9, -0.9),
                  radius: 1.1,
                  colors: [Color(0x3352B2D5), Color(0x0052B2D5)],
                ),
              ),
            ),
            // Rising chart lines, as on the allotment banner beside it.
            const Positioned.fill(child: CustomPaint(painter: _RisingLines())),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Tag(
                        icon: !hideGmp
                            ? Icons.local_fire_department_rounded
                            : rated
                            ? Icons.star_rounded
                            : Icons.event_rounded,
                        label: !hideGmp
                            ? l10n.hotGmp
                            : rated
                            ? l10n.hotRated
                            : statusLabel(l10n, ipo.status),
                        color: _amber,
                      ),
                      const SizedBox(width: 8),
                      if (countdown != null)
                        // All the room beside the tag: a Spacer here would
                        // take half of it and cut the countdown short.
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 14,
                                color: _sky,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  countdown!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.labelMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    ipo.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      boardLabel(l10n, ipo.board),
                      ?dates,
                      priceBand(ipo),
                    ].join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (hideGmp && !_hasFigure(ipo))
                        // No bids to show; the size of the issue is known.
                        if (ipo.issueSizeCrore == null)
                          const SizedBox.shrink()
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _Caption(l10n.labelIssueSize),
                              Text(
                                issueSize(ipo),
                                style: text.titleSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          )
                      else if (hideGmp)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Caption(l10n.labelSubscription),
                            Text(
                              Fmt.times(ipo.subscriptionTotal),
                              style: text.headlineSmall?.copyWith(
                                color: _mint,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Caption(l10n.labelGmp),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  Fmt.inr(ipo.gmp),
                                  style: text.headlineSmall?.copyWith(
                                    color: _mint,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (percent != null) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _mint.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.trending_up_rounded,
                                          size: 14,
                                          color: _mint,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          Fmt.percent(percent),
                                          style: text.labelMedium?.copyWith(
                                            color: _mint,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      const Spacer(),
                      if (ipo.minInvestment != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Caption(l10n.labelMinInvestment),
                            Text(
                              Fmt.inr(ipo.minInvestment),
                              style: text.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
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

class _RisingLines extends CustomPainter {
  const _RisingLines();

  // Three echoes of one zigzag climbing to the top right, in fractions of
  // the slide: the newest brightest, the older ones fading below it.
  static const _points = [
    Offset(0.42, 0.95),
    Offset(0.58, 0.70),
    Offset(0.68, 0.80),
    Offset(0.82, 0.42),
    Offset(0.90, 0.48),
    Offset(1.02, 0.12),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var echo = 0; echo < 3; echo++) {
      final drop = echo * 0.09;
      final path = Path();
      for (var i = 0; i < _points.length; i++) {
        final p = _points[i];
        final point = Offset(p.dx * size.width, (p.dy + drop) * size.height);
        i == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.20 - echo * 0.06)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RisingLines oldDelegate) => false;
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, this.icon, this.color = Colors.white});

  final String label;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Colors.white.withValues(alpha: 0.62),
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
    ),
  );
}
