import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/gmp_series.dart';
import '../providers/ipo_providers.dart';
import 'ipo_ui.dart';

/// One IPO in the list: who it is, its bidding window and countdown, the
/// three numbers people scan for — subscription (or GMP), price band,
/// minimum investment — and the issue size as fresh issue + offer for sale.
///
/// A countdown ring, soft chips and the issue split, on frosted "aurora
/// glass" whose headline figure glows — in both themes.
class IpoCard extends ConsumerWidget {
  const IpoCard({required this.ipo, this.hideGmp = false, super.key});

  final Ipo ipo;

  /// Subscription in GMP's place, without the GMP trend (sparkline, change
  /// since yesterday). The page showing the card decides, since the site
  /// owner switches GMP off page by page.
  final bool hideGmp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final market = MarketColors.of(context);
    final today = ref.watch(istTodayProvider);
    final trend = hideGmp
        ? null
        : ref.watch(gmpTrendsProvider.select((trends) => trends[ipo.slug]));
    final countdown = timelineLabel(AppLocalizations.of(context), ipo, today);
    // Live issues (open, upcoming, in allotment) carry the theme colour;
    // the rest stay neutral. Only the last day turns red.
    final live = switch (ipo.status) {
      IpoStatus.open || IpoStatus.upcoming || IpoStatus.allotment => true,
      _ => false,
    };
    final facts = _Facts(
      ipo: ipo,
      today: today,
      hideGmp: hideGmp,
      trend: trend,
      countdown: countdown,
      accent: scheme.primary,
      live: live,
      urgentColor: market.down,
    );

    return Pressable(child: _CardView(facts: facts));
  }
}

/// Everything both looks show, worked out once.
class _Facts {
  _Facts({
    required this.ipo,
    required this.today,
    required this.hideGmp,
    required this.trend,
    required this.countdown,
    required this.accent,
    required this.live,
    required this.urgentColor,
  });

  final Ipo ipo;
  final CalendarDate today;
  final bool hideGmp;
  final GmpTrend? trend;
  final ({String text, bool urgent})? countdown;
  final Color accent;
  final bool live;
  final Color urgentColor;

  bool get urgent => countdown?.urgent ?? false;

  /// The countdown's colour: red on the day itself.
  Color get countdownColor => urgent ? urgentColor : accent;

  void open(BuildContext context) =>
      context.push(RoutePaths.ipoDetail(ipo.slug));

  /// "Mainboard · 18 – 22 Dec".
  String subtitle(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final open = ipo.openDate;
    final close = ipo.closeDate;
    String full(CalendarDate date) =>
        DateFormat('d MMM', locale).format(date.toUtcDateTime());
    String? range;
    if (open != null && close != null) {
      range = open.year == close.year && open.month == close.month
          ? '${DateFormat('d', locale).format(open.toUtcDateTime())}'
                ' – ${full(close)}'
          : '${full(open)} – ${full(close)}';
    } else if (open ?? close case final date?) {
      range = full(date);
    }
    return [boardLabel(l10n, ipo.board), ?range].join('  ·  ');
  }

  /// The days the issue takes bids, counting both ends, when known.
  int? get windowDays {
    final open = ipo.openDate;
    final close = ipo.closeDate;
    if (open == null || close == null) return null;
    final days = open.daysUntil(close) + 1;
    return days > 0 ? days : null;
  }

  /// How much of the countdown is still to run, 0 to 1, for the ring: the
  /// share of the bidding window left while open; a full ring otherwise.
  double get remaining {
    final span = windowDays;
    final open = ipo.openDate;
    if (ipo.status != IpoStatus.open || span == null || open == null) {
      return 1;
    }
    final day = today.isBefore(open) ? 0 : open.daysUntil(today) + 1;
    return ((span - day + 1) / span).clamp(0.0, 1.0);
  }

  /// The small words under the ring's number: "days left", "to open",
  /// "to listing".
  String ringCaption(AppLocalizations l10n, int days) => switch (ipo.status) {
    IpoStatus.open =>
      l10n.daysLeft(days).replaceFirst(RegExp(r'^\s*\d+\s*'), ''),
    IpoStatus.upcoming => l10n.ringToOpen,
    _ => l10n.ringToList,
  };

  /// Issue size in crore with its fresh and OFS parts, when known.
  ({
    ({double value, bool exact}) total,
    double? fresh,
    bool freshExact,
    double? ofs,
    bool ofsExact,
  })?
  get issue {
    final total = ipo.issueSizeCrore;
    if (total == null) return null;
    final split = ipo.details.issueSplit;
    ({double value, bool exact})? part(double? crore, double? shares) {
      if (crore != null) return (value: crore, exact: true);
      final price = ipo.priceBandHigh;
      if (shares == null || price == null || price <= 0) return null;
      return (value: shares * price / 1e7, exact: false);
    }

    final fresh = split == null
        ? null
        : part(split.freshCrore, split.freshShares);
    final ofs = split == null ? null : part(split.ofsCrore, split.ofsShares);
    return (
      total: total,
      fresh: fresh?.value,
      freshExact: fresh?.exact ?? true,
      ofs: ofs?.value,
      ofsExact: ofs?.exact ?? true,
    );
  }

  String? deltaNote(AppLocalizations l10n) {
    final delta = Fmt.delta(trend?.delta);
    return delta == null ? null : l10n.gmpSinceYesterday(delta);
  }

  /// The headline figure: subscription, or GMP while GMP is shown.
  Widget headline(TextStyle? style, {Color? color}) => hideGmp
      ? SubscriptionValue(ipo: ipo, style: style, color: color)
      : GmpValue(ipo: ipo, style: style, color: color);

  String headlineLabel(AppLocalizations l10n) =>
      hideGmp ? l10n.labelSubscription : l10n.labelGmp;

  /// Price band, then minimum investment — or the listing price once listed.
  List<({String label, String value, String? note})> secondFigures(
    AppLocalizations l10n,
  ) => [
    (label: l10n.labelPriceBand, value: priceBand(ipo), note: null),
    if (ipo.listingPrice != null)
      (
        label: l10n.labelListedAt,
        value: Fmt.inr(ipo.listingPrice),
        note: ipo.listingGainPct == null
            ? null
            : Fmt.percent(ipo.listingGainPct),
      )
    else
      (
        label: l10n.labelMinInvestment,
        value: Fmt.inr(ipo.minInvestment),
        note: ipo.minLots > 1 ? minLotsNote(l10n, ipo) : null,
      ),
  ];
}

// ---------------------------------------------------------------------------
// The card: layout "K" (countdown ring, three chips, issue split) in the
// "aurora glass" finish — a frosted see-through pane, a glow of the status
// colour in the corner, a glowing headline figure and glass chips. The same
// in both themes, tuned for each.
// ---------------------------------------------------------------------------

class _CardView extends StatelessWidget {
  const _CardView({required this.facts});

  final _Facts facts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ipo = facts.ipo;
    final accent = facts.accent;
    final figures = facts.secondFigures(l10n);
    final glass = _Glass.of(context);

    return _Pane(
      onTap: () => facts.open(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(
            facts: facts,
            leading: facts.countdown == null
                ? CompanyMonogram(name: ipo.displayName, size: 46, glow: true)
                : _CountdownRing(facts: facts, size: 52),
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Chip(
                    color: accent.withValues(alpha: isDark ? 0.14 : 0.12),
                    labelColor: accent,
                    label: facts.headlineLabel(l10n),
                    note: facts.hideGmp ? null : facts.deltaNote(l10n),
                    child: facts.headline(
                      theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        height: 1.1,
                        shadows: [
                          Shadow(
                            color: accent.withValues(
                              alpha: isDark ? 0.6 : 0.35,
                            ),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      color: facts.live ? accent : null,
                    ),
                  ),
                ),
                for (final figure in figures) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Chip(
                      color: glass.chip,
                      label: figure.label,
                      note: figure.note,
                      child: _FigureText(figure.value),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (facts.issue != null) ...[
            const SizedBox(height: 9),
            CustomPaint(
              painter: _DashedLine(color: glass.dash),
              child: const SizedBox(height: 1),
            ),
            const SizedBox(height: 9),
            _IssueSplit(facts: facts),
          ],
        ],
      ),
    );
  }
}

/// The card's pane: the same as the app's other cards (Top subscribed and
/// the rest), the theme's card fill and light edge, no glow.
class _Pane extends StatelessWidget {
  const _Pane({required this.onTap, required this.child});

  static const double _radius = 22;

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardShape = theme.cardTheme.shape;
    final edge = cardShape is OutlinedBorder
        ? cardShape.side.color
        : _Glass.of(context).rim;
    return DecoratedBox(
      // No drop shadow: the pane is see-through, and a shadow under it
      // would show through as a dark band.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius),
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        border: Border.all(color: edge),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 14, 13),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A listed issue's result, in the same look as [IpoCard]: who it is, the
/// day it listed, the price it opened at, the price it was sold at, and the
/// gain or loss between the two.
class ListedIpoCard extends StatelessWidget {
  const ListedIpoCard({required this.ipo, super.key});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final chip = _Glass.of(context).chip;
    final gain = ipo.listingGainPct;
    final tint = MarketColors.of(context).forSign(gain);
    final listed = ipo.listingPrice;
    final issue = ipo.priceBandHigh;
    return Pressable(
      child: _Pane(
        onTap: () => context.push(RoutePaths.ipoDetail(ipo.slug)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CompanyMonogram(name: ipo.displayName, size: 46, glow: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ipo.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          l10n.listedOn(
                            Fmt.date(
                              ipo.listingDate,
                              locale: locale,
                              year: true,
                            ),
                          ),
                          boardLabel(l10n, ipo.board),
                        ].join('  ·  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _Chip(
                      color: chip,
                      label: l10n.labelListedAt,
                      child: _FigureText(Fmt.inr(listed)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Chip(
                      color: chip,
                      label: l10n.labelIssuePrice,
                      child: _FigureText(Fmt.inr(issue)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Chip(
                      color: tint?.withValues(alpha: 0.14) ?? chip,
                      labelColor: tint,
                      label: gain != null && gain < 0
                          ? l10n.labelListingLoss
                          : l10n.labelListingGain,
                      note: gain == null || listed == null || issue == null
                          ? null
                          // Flat still has its line, so the cards match.
                          : Fmt.delta(listed - issue) ?? Fmt.inr(0),
                      child: _FigureText(Fmt.percent(gain), color: tint),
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

/// The glass finish's colours for the current theme: white panes, washed
/// thinly over the dark liquid background and thickly over the light one.
final class _Glass {
  const _Glass({
    required this.rim,
    required this.chip,
    required this.dash,
    required this.track,
  });

  factory _Glass.of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  static final _dark = _Glass(
    rim: Colors.white.withValues(alpha: 0.16),
    chip: Colors.white.withValues(alpha: 0.07),
    dash: Colors.white.withValues(alpha: 0.18),
    track: Colors.white.withValues(alpha: 0.14),
  );

  static final _light = _Glass(
    rim: Colors.white.withValues(alpha: 0.9),
    chip: Colors.white.withValues(alpha: 0.6),
    dash: const Color(0xFF0B3F53).withValues(alpha: 0.18),
    track: const Color(0xFF0B3F53).withValues(alpha: 0.10),
  );

  final Color rim;
  final Color chip;
  final Color dash;
  final Color track;
}

// ---------------------------------------------------------------------------
// Shared pieces.
// ---------------------------------------------------------------------------

/// Leading mark (countdown ring or monogram), name, "Mainboard · 18 – 22
/// Dec", and the status pill in the top-right corner.
class _Header extends StatelessWidget {
  const _Header({required this.facts, required this.leading});

  final _Facts facts;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    // The status pill sits in the top-right corner.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        leading,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                facts.ipo.displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                facts.subtitle(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Open is always green, the last day included: the countdown ring
        // alone turns red for that.
        StatusPill(status: facts.ipo.status),
      ],
    );
  }
}

/// The days to the next step in a ring that drains as the bidding window
/// runs out, with "days left" in small type under the number; on the day
/// itself an icon and the word ("Last day") instead.
class _CountdownRing extends StatelessWidget {
  const _CountdownRing({required this.facts, required this.size});

  final _Facts facts;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = facts.countdownColor;
    final days = facts.ipo.daysToMilestone(facts.today) ?? 0;
    final caption = theme.textTheme.labelSmall?.copyWith(
      color: color,
      fontWeight: FontWeight.w800,
      fontSize: 9,
      height: 1.1,
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(
            progress: facts.urgent ? 1 : facts.remaining,
            color: color,
            track: _Glass.of(context).track,
          ),
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: days == 0
                      ? [
                          Icon(
                            facts.ipo.status == IpoStatus.open
                                ? Icons.local_fire_department_rounded
                                : Icons.event_available_rounded,
                            color: color,
                            size: 18,
                          ),
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: size - 18),
                            child: Text(
                              facts.countdown?.text ?? '',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: caption,
                            ),
                          ),
                        ]
                      : [
                          Text(
                            '$days',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                              height: 1,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            facts.ringCaption(l10n, days),
                            maxLines: 1,
                            style: caption,
                          ),
                        ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 4.5;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// A glass chip with a label over a figure: the card's numbers row.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.color,
    required this.label,
    required this.child,
    this.labelColor,
    this.note,
  });

  final Color color;
  final String label;
  final Widget child;
  final Color? labelColor;
  final String? note;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
    ),
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Label(label, color: labelColor),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: child,
          ),
          if (note != null) _Note(note!),
        ],
      ),
    ),
  );
}

class _FigureText extends StatelessWidget {
  const _FigureText(this.value, {this.color});

  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    value,
    maxLines: 1,
    style: Theme.of(context).textTheme.titleSmall?.copyWith(
      color: color,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}

/// "PRICE BAND": small, spaced capitals, shrunk rather than cut.
class _Label extends StatelessWidget {
  const _Label(this.text, {this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color ?? theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// "ISSUE SIZE ₹1,100 Cr" beside a bar split into fresh issue and offer
/// for sale, each part carrying its own amount, so the card needs no key
/// line under it. A part known only in shares is valued at the cap price
/// and marked approximate (≈).
class _IssueSplit extends StatelessWidget {
  const _IssueSplit({required this.facts});

  final _Facts facts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final issue = facts.issue!;
    final fresh = (issue.fresh ?? 0) > 0 ? issue.fresh : null;
    final ofs = (issue.ofs ?? 0) > 0 ? issue.ofs : null;
    final total = facts.issue!.total;

    return MergeSemantics(
      child: Row(
        children: [
          _Label(l10n.labelIssueSize),
          const SizedBox(width: 8),
          Text(
            Fmt.crore(total.value, exact: total.exact),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (fresh != null || ofs != null) ...[
            const SizedBox(width: 10),
            Expanded(
              child: _SplitBar(
                accent: facts.accent,
                track: _Glass.of(context).track,
                fresh: fresh == null
                    ? null
                    : '${l10n.splitFresh} ${Fmt.crore(fresh, exact: issue.freshExact)}',
                ofs: ofs == null
                    ? null
                    : '${l10n.splitOfs} ${Fmt.crore(ofs, exact: issue.ofsExact)}',
                freshShare: fresh == null
                    ? 0
                    : ofs == null
                    ? 1
                    : fresh / (fresh + ofs),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The issue's two parts as glossy pills that fill in from the left: fresh
/// issue solid in the accent with a soft glow, offer for sale striped, each
/// with its amount on it. Each part gets at least a third of the bar so its
/// words fit; the amounts carry the exact split.
class _SplitBar extends StatelessWidget {
  const _SplitBar({
    required this.accent,
    required this.track,
    required this.fresh,
    required this.ofs,
    required this.freshShare,
  });

  final Color accent;
  final Color track;
  final String? fresh;
  final String? ofs;
  final double freshShare;

  static const _height = 24.0;
  static const _gap = 3.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final both = fresh != null && ofs != null;
    final share = both
        ? freshShare.clamp(0.34, 0.66)
        : (fresh != null ? 1.0 : 0.0);
    final onAccent =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.light
        ? const Color(0xFF07202B)
        : Colors.white;
    final ink = theme.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    const radius = BorderRadius.all(Radius.circular(_height / 2));

    Widget label(String text, Color color, double t) => Opacity(
      opacity: ((t - 0.55) / 0.45).clamp(0.0, 1.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, maxLines: 1, style: ink?.copyWith(color: color)),
          ),
        ),
      ),
    );

    return ExcludeSemantics(
      child: SizedBox(
        height: _height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth - (both ? _gap : 0);
            return DecoratedBox(
              decoration: BoxDecoration(color: track, borderRadius: radius),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: still ? 1 : 0, end: 1),
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) => Row(
                  children: [
                    if (fresh case final fresh?)
                      Container(
                        width: width * share * t,
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          gradient: LinearGradient(
                            colors: [
                              accent,
                              Color.lerp(accent, Colors.white, 0.28)!,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.38),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        // A sheen across the top half, like glass.
                        foregroundDecoration: const BoxDecoration(
                          borderRadius: radius,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
                            stops: [0, 0.55],
                          ),
                        ),
                        child: label(fresh, onAccent, t),
                      ),
                    if (both) const SizedBox(width: _gap),
                    if (ofs case final ofs?)
                      SizedBox(
                        width: width * (1 - share) * t,
                        child: ClipRRect(
                          borderRadius: radius,
                          child: CustomPaint(
                            painter: _Stripes(accent),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: radius,
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.45),
                                ),
                              ),
                              child: label(ofs, accent, t),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Diagonal stripes in a pale wash of [color], for the offer-for-sale part.
class _Stripes extends CustomPainter {
  _Stripes(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = color.withValues(alpha: 0.12),
    );
    final line = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..strokeWidth = 2.5;
    for (var x = -size.height; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), line);
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => old.color != color;
}

class _DashedLine extends CustomPainter {
  _DashedLine({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 5.0;
    const gap = 4.0;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + dash, size.width), 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLine old) => old.color != color;
}

/// The company's first letter on a colour of its own, so a list of names
/// becomes a list of faces. The same name always gets the same colour.
class CompanyMonogram extends StatelessWidget {
  const CompanyMonogram({
    required this.name,
    this.size = 40,
    this.glow = false,
    super.key,
  });

  final String name;
  final double size;

  /// A soft shadow of its own colour, for dark glass.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hue = (name.codeUnits.fold(7, (h, c) => h * 31 + c) % 360).toDouble();
    final base = HSLColor.fromAHSL(1, hue, 0.55, isDark ? 0.55 : 0.42);
    final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.32),
          boxShadow: glow
              ? [
                  BoxShadow(
                    color: base.toColor().withValues(alpha: 0.45),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              base.toColor(),
              base
                  .withHue((hue + 40) % 360)
                  .withLightness(isDark ? 0.45 : 0.32)
                  .toColor(),
            ],
          ),
        ),
        child: Text(
          letter,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.44,
          ),
        ),
      ),
    );
  }
}
