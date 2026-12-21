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

/// One IPO in the list: what it is, where it stands, and the three numbers
/// people scan for — GMP, price band, minimum investment.
class IpoCard extends ConsumerWidget {
  const IpoCard({required this.ipo, this.hideGmp = false, super.key});

  final Ipo ipo;

  /// Subscription in GMP's place, without the GMP trend (sparkline, change
  /// since yesterday). The page showing the card decides, since the site
  /// owner switches GMP off page by page.
  final bool hideGmp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(istTodayProvider);
    final trend = hideGmp
        ? null
        : ref.watch(gmpTrendsProvider.select((trends) => trends[ipo.slug]));
    final countdown = timelineLabel(l10n, ipo, today);
    final market = MarketColors.of(context);
    // Live issues carry their status colour down the card's left edge, with
    // a faint wash behind the header, so they stand apart from the rest.
    final accent = switch (ipo.status) {
      IpoStatus.open => market.up,
      IpoStatus.upcoming => theme.colorScheme.primary,
      IpoStatus.allotment => market.warn,
      _ => null,
    };

    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final hasDates = ipo.openDate != null || ipo.closeDate != null;
    final tint = accent ?? scheme.primary;
    final heroStyle = theme.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w900,
      height: 1.1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Pressable(
      child: Container(
        // A glassy sheen: light catching the pane's top-left corner.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.center,
            colors: [
              Colors.white.withValues(alpha: isDark ? 0.07 : 0.35),
              Colors.white.withValues(alpha: 0),
            ],
          ),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: (accent ?? const Color(0xFF0B3F53)).withValues(
                      alpha: accent == null ? 0.08 : 0.16,
                    ),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Card(
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(
              color: (accent ?? scheme.outlineVariant).withValues(
                alpha: accent == null ? 0.6 : 0.45,
              ),
            ),
          ),
          child: InkWell(
            onTap: () => context.push(RoutePaths.ipoDetail(ipo.slug)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Who it is, and where it stands.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CompanyMonogram(name: ipo.displayName, size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ipo.displayName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              boardLabel(l10n, ipo.board),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusPill(status: ipo.status),
                    ],
                  ),
                  // When: the bidding window and the countdown, on one line.
                  if (hasDates || countdown != null) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (hasDates) _IssueDates(ipo: ipo),
                        if (countdown != null)
                          _CountdownChip(
                            text: countdown.text,
                            urgent: countdown.urgent,
                            color: countdown.urgent
                                ? market.down
                                : accent ?? scheme.onSurfaceVariant,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  // The numbers: the headline one large on a tinted tile,
                  // the other two stacked beside it, label over value.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _HeroFigure(
                            tint: tint,
                            label: hideGmp
                                ? l10n.labelSubscription
                                : l10n.labelGmp,
                            note: hideGmp ? null : _deltaNote(l10n, trend),
                            sparkline: trend == null
                                ? null
                                : Sparkline(values: trend.spark),
                            child: hideGmp
                                ? SubscriptionValue(ipo: ipo, style: heroStyle)
                                : GmpValue(ipo: ipo, style: heroStyle),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest.withValues(
                                alpha: isDark ? 0.35 : 0.55,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _InfoRow(
                                  label: l10n.labelPriceBand,
                                  value: priceBand(ipo),
                                ),
                                const SizedBox(height: 10),
                                if (ipo.listingPrice != null)
                                  _InfoRow(
                                    label: l10n.labelListedAt,
                                    value: Fmt.inr(ipo.listingPrice),
                                    note: ipo.listingGainPct == null
                                        ? null
                                        : Fmt.percent(ipo.listingGainPct),
                                  )
                                else
                                  _InfoRow(
                                    label: l10n.labelMinInvestment,
                                    value: Fmt.inr(ipo.minInvestment),
                                    note: ipo.minLots > 1
                                        ? minLotsNote(l10n, ipo)
                                        : null,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String? _deltaNote(AppLocalizations l10n, GmpTrend? trend) {
    final delta = Fmt.delta(trend?.delta);
    return delta == null ? null : l10n.gmpSinceYesterday(delta);
  }
}

/// The card's headline number (GMP, or subscription) large on a tinted
/// tile, its label above and the GMP trend line under it.
class _HeroFigure extends StatelessWidget {
  const _HeroFigure({
    required this.tint,
    required this.label,
    required this.child,
    this.note,
    this.sparkline,
  });

  final Color tint;
  final String label;
  final Widget child;
  final String? note;
  final Widget? sparkline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tint.withValues(alpha: 0.20), tint.withValues(alpha: 0.06)],
        ),
        border: Border.all(color: tint.withValues(alpha: 0.30)),
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: muted,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: child,
            ),
            if (note != null) ...[
              const SizedBox(height: 2),
              Text(
                note!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
            if (sparkline != null) ...[const SizedBox(height: 6), sparkline!],
          ],
        ),
      ),
    );
  }
}

/// A small label over its value: "PRICE BAND / ₹88 – ₹94".
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.note});

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: muted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (note != null)
            Text(
              note!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
        ],
      ),
    );
  }
}

/// What happens next ("Last day", "2 days left", "Opens tomorrow") as a
/// chip with a clock. On the day itself it turns solid red with a flame,
/// so a closing issue cannot be missed.
class _CountdownChip extends StatelessWidget {
  const _CountdownChip({
    required this.text,
    required this.urgent,
    required this.color,
  });

  final String text;
  final bool urgent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final foreground = urgent ? onColor : color;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: urgent ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        boxShadow: urgent
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              urgent
                  ? Icons.local_fire_department_rounded
                  : Icons.schedule_rounded,
              size: 14,
              color: foreground,
            ),
            const SizedBox(width: 4),
            Text(
              text,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// When bidding opens and closes, on a softly tinted chip: "Dec 17 → Dec 21".
/// Green while the issue is taking bids, the brand colour otherwise.
class _IssueDates extends StatelessWidget {
  const _IssueDates({required this.ipo});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final accent = ipo.status == IpoStatus.open
        ? MarketColors.of(context).up
        : scheme.primary;
    final dateStyle = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
      color: scheme.onSurface,
      letterSpacing: 0.1,
    );

    String format(CalendarDate? date) => date == null
        ? Fmt.dash
        : DateFormat('MMM d', locale).format(date.toUtcDateTime());

    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(format(ipo.openDate), maxLines: 1, style: dateStyle),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.arrow_forward_rounded, size: 14, color: accent),
            ),
            Flexible(
              child: Text(format(ipo.closeDate), maxLines: 1, style: dateStyle),
            ),
          ],
        ),
      ),
    );
  }
}

/// The company's first letter on a colour of its own, so a list of names
/// becomes a list of faces. The same name always gets the same colour.
class CompanyMonogram extends StatelessWidget {
  const CompanyMonogram({required this.name, this.size = 40, super.key});

  final String name;
  final double size;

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
