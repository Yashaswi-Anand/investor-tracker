import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../ipo/domain/entities/ipo.dart';
import '../../../ipo/presentation/providers/ipo_providers.dart';
import '../../../ipo/presentation/widgets/ipo_ui.dart';
import '../../domain/entities/news_article.dart';

/// The cover the app draws for an article without a photo of its own: the
/// deep teal of the featured card, a glowing candle chart climbing out of
/// the corner, the company, and the one figure the story is about.
///
/// Drawn on a fixed 360 by 189 board and scaled to fit, so it reads the
/// same on every phone and at every text size, as a picture should.
class NewsCover extends ConsumerWidget {
  const NewsCover({required this.article, super.key});

  final NewsArticle article;

  static const _width = 360.0;
  static const _height = 360 * 630 / 1200;

  static const _mint = Color(0xFF7EE2A8);
  static const _mist = Color(0xFFF2F6F7);
  static const _soft = Color(0xFFCDE0E7);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final slug = article.ipoSlug;
    final ipo = slug == null ? null : ref.watch(ipoPreviewProvider(slug));
    final subject = coverSubject(article, ipo);
    final figure = coverFigure(l10n, article.title, ipo);
    final tag = ipo == null
        ? l10n.newsTitle
        : '${boardLabel(l10n, ipo.board)} IPO';
    final published = article.published;
    final when = published == null
        ? null
        : Fmt.date(
            CalendarDate.istOf(published),
            locale: Localizations.localeOf(context).toLanguageTag(),
            year: true,
          );

    return ExcludeSemantics(
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: MediaQuery.withNoTextScaling(
            child: SizedBox(
              width: _width,
              height: _height,
              child: _board(context, subject, figure, tag, when),
            ),
          ),
        ),
      ),
    );
  }

  Widget _board(
    BuildContext context,
    String? subject,
    CoverFigure? figure,
    String tag,
    String? when,
  ) {
    final text = Theme.of(context).textTheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: BrandColors.heroGround,
            ),
          ),
        ),
        // Light falling from the top right.
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.85, -0.95),
              radius: 1.05,
              colors: [Color(0x5552B2D5), Color(0x0052B2D5)],
            ),
          ),
        ),
        CustomPaint(painter: _ChartPainter(seed: article.slug.hashCode)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const BrandMark(height: 13),
                  const SizedBox(width: 6),
                  Text(
                    'IPO Investor',
                    style: text.labelMedium?.copyWith(
                      color: _mist,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const Spacer(),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
                      child: Text(
                        tag.toUpperCase(),
                        style: text.labelSmall?.copyWith(
                          color: _soft,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: 196,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subject != null)
                      Text(
                        subject,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge?.copyWith(
                          color: _mist,
                          fontSize: 21,
                          height: 1.08,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                    if (figure != null) ...[
                      SizedBox(height: subject == null ? 0 : 7),
                      Text(
                        figure.label.toUpperCase(),
                        style: text.labelSmall?.copyWith(
                          color: _soft,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        figure.value,
                        maxLines: 1,
                        style: text.headlineSmall?.copyWith(
                          color: _mint,
                          fontSize: subject == null ? 34 : 25,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(
                              color: _mint.withValues(alpha: 0.55),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (when != null) ...[
                const SizedBox(height: 8),
                Text(
                  when,
                  style: text.labelSmall?.copyWith(
                    color: _soft.withValues(alpha: 0.8),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The figure a cover leads with, and what it is.
typedef CoverFigure = ({String label, String value});

/// Who the story is about: the IPO's name, else the company the article
/// names, else the words of the headline before the first word of the
/// news itself ("Transline Technologies IPO Opens..." is about Transline
/// Technologies). Null when nothing names a company.
String? coverSubject(NewsArticle article, Ipo? ipo) {
  if (ipo != null) return ipo.displayName;
  final company = article.company?.trim();
  if (company != null && company.isNotEmpty) {
    return company.replaceAll(
      RegExp(r'\s+(Limited|Ltd\.?)$', caseSensitive: false),
      '',
    );
  }
  final cut = RegExp(
    r'\s(IPO|IPOs|SME|Public|Initial|Files|Submits|Seeks|Secures|Gets|'
    r'Raises|Plans|Opens|Lists|Debuts|Shares|Sets|Fixes|Launches|and)\b',
  ).firstMatch(article.title);
  if (cut == null) return null;
  final head = article.title.substring(0, cut.start).trim();
  final words = head.split(RegExp(r'\s+'));
  // One word ("India", "Sebi") is a topic, not a company.
  if (words.length < 2 || words.length > 5) return null;
  // A company is named in capitals; a lower-case word ("Sebi tightens")
  // means the headline is already into what happened.
  if (words.any((word) => !RegExp(r'^[A-Z0-9&(]').hasMatch(word))) return null;
  // Stories led by a regulator or the market are not about one company.
  const topics = {
    'sebi',
    'india',
    'indian',
    'nse',
    'bse',
    'rbi',
    'ipo',
    'market',
    'markets',
    'primary',
    'sme',
  };
  if (topics.contains(words.first.toLowerCase())) return null;
  return head;
}

/// The number the story turns on, read from the headline in the order a
/// reader cares: how many times it was booked, the price band, the size of
/// the issue. Failing those, the IPO's own subscription or price band.
CoverFigure? coverFigure(AppLocalizations l10n, String title, Ipo? ipo) {
  String group(String digits) =>
      Fmt.number(num.tryParse(digits.replaceAll(',', '')) ?? 0);

  final times = RegExp(r'(\d+(?:\.\d+)?)\s?x\b').firstMatch(title);
  if (times != null) {
    return (label: l10n.labelSubscription, value: '${times.group(1)}x');
  }
  final band = RegExp(
    r'Rs\.?\s?([\d,]+)\s?(?:-|–|to)\s?([\d,]+)',
  ).firstMatch(title);
  if (band != null) {
    return (
      label: l10n.labelPriceBand,
      value: '₹${group(band.group(1)!)}–${group(band.group(2)!)}',
    );
  }
  final size = RegExp(
    r'Rs\.?\s?([\d,]+(?:\.\d+)?)\s?(?:Crore|Cr)\b',
    caseSensitive: false,
  ).firstMatch(title);
  if (size != null) {
    return (label: l10n.labelIssueSize, value: '₹${size.group(1)} Cr');
  }
  if (ipo == null) return null;
  final subscribed = ipo.subscriptionTotal;
  if (subscribed != null && subscribed > 0) {
    return (label: l10n.labelSubscription, value: Fmt.times(subscribed));
  }
  final low = ipo.priceBandLow;
  final high = ipo.priceBandHigh;
  if (low != null && high != null) {
    return (
      label: l10n.labelPriceBand,
      value: low == high
          ? Fmt.inr(high)
          : '${Fmt.inr(low)}–${Fmt.number(high)}',
    );
  }
  return null;
}

/// Candles climbing out of the bottom right with a glowing line along
/// their closes, over a faint grid. [seed] varies the candles a little
/// from story to story, so a list of covers is not a row of copies.
class _ChartPainter extends CustomPainter {
  const _ChartPainter({required this.seed});

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // A faint grid, fading towards the text on the left.
    final grid = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.07),
        ],
      ).createShader(Offset.zero & size)
      ..strokeWidth = 0.6;
    for (var y = h * 0.25; y < h; y += h * 0.18) {
      canvas.drawLine(Offset(w * 0.35, y), Offset(w, y), grid);
    }

    final random = math.Random(seed);
    const count = 9;
    final left = w * 0.575;
    final step = (w - left - 10) / count;
    final closes = <Offset>[];
    var level = h * 0.9;
    for (var i = 0; i < count; i++) {
      final x = left + step * (i + 0.5);
      final rise = h * (0.06 + random.nextDouble() * 0.06);
      final down = i > 0 && random.nextDouble() < 0.28;
      final open = level;
      final close = math.max(
        h * 0.24,
        down ? level + rise * 0.4 : level - rise,
      );
      final top =
          math.min(open, close) - h * (0.02 + random.nextDouble() * 0.03);
      final bottom =
          math.max(open, close) + h * (0.015 + random.nextDouble() * 0.025);
      // Later candles are brighter, as the eye travels up the chart.
      final strength = 0.35 + 0.65 * (i / (count - 1));
      final colour = down ? const Color(0xFFFFB4A8) : const Color(0xFF7EE2A8);
      final paint = Paint()..color = colour.withValues(alpha: 0.55 * strength);
      canvas
        ..drawLine(
          Offset(x, top),
          Offset(x, bottom),
          Paint()
            ..color = colour.withValues(alpha: 0.45 * strength)
            ..strokeWidth = 1,
        )
        ..drawRRect(
          RRect.fromLTRBR(
            x - step * 0.26,
            math.min(open, close),
            x + step * 0.26,
            math.max(math.max(open, close), math.min(open, close) + 1.5),
            const Radius.circular(1.2),
          ),
          paint,
        );
      closes.add(Offset(x, close));
      level = close;
    }

    // The trend through the closes, with a soft glow under it.
    final line = Path()..moveTo(closes.first.dx, closes.first.dy);
    for (var i = 1; i < closes.length; i++) {
      final a = closes[i - 1];
      final b = closes[i];
      final mid = (a.dx + b.dx) / 2;
      line.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    final area = Path.from(line)
      ..lineTo(closes.last.dx, h)
      ..lineTo(closes.first.dx, h)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF7EE2A8).withValues(alpha: 0.22),
              const Color(0xFF7EE2A8).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTRB(left, h * 0.2, w, h)),
      )
      ..drawPath(
        line,
        Paint()
          ..color = const Color(0xFF7EE2A8).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(
        line,
        Paint()
          ..color = const Color(0xFFB8F5D2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    // A bright point where the chart ends.
    final end = closes.last;
    canvas
      ..drawCircle(
        end,
        6,
        Paint()
          ..color = const Color(0xFF7EE2A8).withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawCircle(end, 2.6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.seed != seed;
}
