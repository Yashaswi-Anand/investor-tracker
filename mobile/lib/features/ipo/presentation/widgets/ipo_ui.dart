import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';

String statusLabel(AppLocalizations l10n, IpoStatus? status) =>
    switch (status) {
      null || IpoStatus.unknown => l10n.filterAll,
      IpoStatus.open => l10n.statusOpen,
      IpoStatus.upcoming => l10n.statusUpcoming,
      IpoStatus.allotment => l10n.statusAllotment,
      IpoStatus.closed => l10n.statusClosed,
      IpoStatus.listed => l10n.statusListed,
    };

String boardLabel(AppLocalizations l10n, IpoBoard board) =>
    board == IpoBoard.sme ? l10n.boardSme : l10n.boardMainboard;

/// The countdown for an issue: what happens next, and whether it is today.
({String text, bool urgent})? timelineLabel(
  AppLocalizations l10n,
  Ipo ipo,
  CalendarDate today,
) {
  final days = ipo.daysToMilestone(today);
  if (days == null) return null;
  final text = switch (ipo.status) {
    IpoStatus.upcoming => switch (days) {
      0 => l10n.opensToday,
      1 => l10n.opensTomorrow,
      _ => l10n.opensInDays(days),
    },
    IpoStatus.open => days == 0 ? l10n.lastDay : l10n.daysLeft(days),
    IpoStatus.closed => switch (days) {
      0 => l10n.listsToday,
      1 => l10n.listsTomorrow,
      _ => l10n.listsInDays(days),
    },
    _ => null,
  };
  return text == null ? null : (text: text, urgent: days == 0);
}

/// "1 lot · 1,200 shares", shown where the minimum is not one lot's price.
String? minLotsNote(AppLocalizations l10n, Ipo ipo) {
  final shares = ipo.minShares;
  if (shares == null) return null;
  return l10n.minLotsNote(ipo.minLots, Fmt.number(shares));
}

/// "₹88 – ₹94", or one price for a fixed-price issue.
String priceBand(Ipo ipo) {
  final low = ipo.priceBandLow;
  final high = ipo.priceBandHigh;
  if (low == null || high == null) return Fmt.inr(high ?? low);
  if (low == high) return Fmt.inr(high);
  return '${Fmt.inr(low)} – ${Fmt.inr(high)}';
}

String issueSize(Ipo ipo) {
  final size = ipo.issueSizeCrore;
  return size == null ? Fmt.dash : Fmt.crore(size.value, exact: size.exact);
}

/// A small coloured label: status or board.
class Pill extends StatelessWidget {
  const Pill({
    required this.label,
    super.key,
    this.background,
    this.foreground,
  });

  final String label;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background ?? scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: foreground ?? scheme.onSurfaceVariant,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({required this.status, super.key, this.openColor});

  final IpoStatus status;

  /// The open pill's colour in place of the market green, for a surface
  /// that wears the theme colour instead.
  final Color? openColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final market = MarketColors.of(context);
    final l10n = AppLocalizations.of(context);
    if (status == IpoStatus.open) {
      return _OpenPill(
        label: l10n.statusLive,
        color: openColor ?? market.up,
      );
    }
    final (Color? bg, Color? fg) = switch (status) {
      IpoStatus.open => (market.up.withValues(alpha: 0.14), market.up),
      IpoStatus.upcoming => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      IpoStatus.allotment => (market.warn.withValues(alpha: 0.16), market.warn),
      _ => (null, null),
    };
    return Pill(
      label: statusLabel(l10n, status),
      background: bg,
      foreground: fg,
    );
  }
}

/// "● LIVE" on solid green, blinking, so an issue taking bids stands out
/// from everything else in the list at a glance. It blinks only where
/// decorative motion is allowed (see [Motion.ambient]).
class _OpenPill extends ConsumerStatefulWidget {
  const _OpenPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  ConsumerState<_OpenPill> createState() => _OpenPillState();
}

class _OpenPillState extends ConsumerState<_OpenPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  /// Full strength down to a third and back, eased so it reads as a blink
  /// rather than a slow fade.
  late final Animation<double> _opacity = Tween<double>(
    begin: 1,
    end: 0.3,
  ).animate(CurvedAnimation(parent: _blink, curve: Curves.easeInOutCubic));

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moving = Motion.ambient(context, ref);
    if (moving && !_blink.isAnimating) {
      unawaited(_blink.repeat(reverse: true));
    } else if (!moving && _blink.isAnimating) {
      _blink
        ..stop()
        ..value = 0;
    }
    final color = widget.color;
    // A light colour (the dark theme's green or blue) takes dark text.
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.light
        ? const Color(0xFF00281A)
        : Colors.white;
    return FadeTransition(
      opacity: _opacity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 4, 11, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: onColor,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: 8),
              ),
              const SizedBox(width: 6),
              Text(
                widget.label.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: onColor,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of equal-width tabs in one rounded track, the chosen one filled:
/// "All | Mainboard | SME". [selected] is an index into [labels], or -1
/// when none of them matches what is on screen.
class ToggleTabs extends StatelessWidget {
  const ToggleTabs({
    required this.labels,
    required this.selected,
    required this.onSelected,
    super.key,
    this.itemPadding = 8,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  /// Space above and below each label; larger makes a taller track.
  final double itemPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(
            alpha: theme.brightness == Brightness.dark ? 0.10 : 0.85,
          ),
        ),
      ),
      child: Row(
        children: [
          for (final (index, label) in labels.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: index == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(index),
                  child: AnimatedContainer(
                    duration: Motion.quick,
                    curve: Curves.easeOut,
                    padding: EdgeInsets.symmetric(vertical: itemPadding),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: index == selected ? scheme.primary : null,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: index == selected
                          ? [
                              BoxShadow(
                                color: scheme.primary.withValues(alpha: 0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: index == selected
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BoardPill extends StatelessWidget {
  const BoardPill({required this.board, super.key});

  final IpoBoard board;

  @override
  Widget build(BuildContext context) =>
      Pill(label: boardLabel(AppLocalizations.of(context), board));
}

/// GMP with its percentage of the price, coloured by direction.
class GmpValue extends StatelessWidget {
  const GmpValue({
    required this.ipo,
    super.key,
    this.style,
    this.showPercent = true,
    this.color,
    this.countUp = false,
  });

  final Ipo ipo;
  final TextStyle? style;
  final bool showPercent;

  /// In place of the up/down colour, for use on a coloured ground.
  final Color? color;

  /// Counts the rupees up from zero when first shown.
  final bool countUp;

  @override
  Widget build(BuildContext context) {
    final gmp = ipo.gmp;
    final base = style ?? Theme.of(context).textTheme.titleMedium!;
    if (gmp == null) return Text(Fmt.dash, style: base);
    final color = this.color ?? MarketColors.of(context).forSign(gmp);
    final pct = ipo.gmpPercent;
    if (countUp && !Motion.reduced(context)) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: gmp),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutQuart,
        builder: (context, shown, _) => _text(
          // The last frame shows the exact figure, not a rounded one.
          shown == gmp ? Fmt.inr(gmp) : Fmt.inr(shown.roundToDouble()),
          pct,
          base,
          color,
        ),
      );
    }
    return _text(Fmt.inr(gmp), pct, base, color);
  }

  Widget _text(String amount, double? pct, TextStyle base, Color? color) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: amount),
          if (showPercent && pct != null)
            TextSpan(
              text: ' (${Fmt.percent(pct)})',
              style: base.copyWith(
                // The theme's text colour would otherwise win here.
                color: color,
                fontSize: (base.fontSize ?? 16) * 0.78,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
      style: base.copyWith(
        color: color,
        fontWeight: FontWeight.w800,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// Total subscription as a multiple, "12.40x" — what stands in for GMP
/// while the site owner has GMP hidden.
class SubscriptionValue extends StatelessWidget {
  const SubscriptionValue({
    required this.ipo,
    super.key,
    this.style,
    this.color,
    this.countUp = false,
  });

  final Ipo ipo;
  final TextStyle? style;

  /// In place of the demand colour, for use on a coloured ground.
  final Color? color;

  /// Counts up from zero when first shown.
  final bool countUp;

  @override
  Widget build(BuildContext context) {
    final total = ipo.subscriptionTotal;
    final base = style ?? Theme.of(context).textTheme.titleMedium!;
    if (total == null) return Text(Fmt.dash, style: base);
    final textStyle = base.copyWith(
      // Oversubscribed reads as demand; under one time, as the lack of it.
      color: color ?? (total >= 1 ? MarketColors.of(context).up : null),
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    if (countUp && !Motion.reduced(context)) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: total),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutQuart,
        builder: (context, shown, _) =>
            Text(Fmt.times(shown), style: textStyle),
      );
    }
    return Text(Fmt.times(total), style: textStyle);
  }
}

/// A label over a value, for stat grids.
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.child,
    super.key,
    this.note,
  });

  final String label;
  final Widget child;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          DefaultTextStyle.merge(
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            child: child,
          ),
          if (note != null) ...[
            const SizedBox(height: 2),
            Text(
              note!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A titled card section on the detail screen.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.title,
    required this.child,
    super.key,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Charts inside wait for the card to be scrolled into view.
    return RevealOnScroll(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// A label–value row.
class KeyValueRow extends StatelessWidget {
  const KeyValueRow({required this.label, required this.value, super.key});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: DefaultTextStyle.merge(
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                child: value,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A tiny GMP trend line for a list row. Decorative: the figures beside it
/// carry the information, so it is hidden from screen readers.
class Sparkline extends StatelessWidget {
  const Sparkline({
    required this.values,
    super.key,
    this.width = 64,
    this.height = 24,
  });

  final List<double> values;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return SizedBox(width: width, height: height);
    final market = MarketColors.of(context);
    final color =
        market.forSign(values.last - values.first) ??
        Theme.of(context).colorScheme.outline;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, height),
        painter: _SparkPainter(values, color),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.color);

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final span = high - low == 0 ? 1 : high - low;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height - 2 - (size.height - 4) * (values[i] - low) / span;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.color != color || !_sameValues(old.values, values);

  static bool _sameValues(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
