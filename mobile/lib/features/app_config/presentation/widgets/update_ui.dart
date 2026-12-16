import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import 'remote_logo.dart';

/// Pieces shared by the update screens: the forced-update page, the
/// "update available" sheet and the "update ready" bar.

/// The app's mark on a white tile, with a green "up" badge in the corner.
/// Pops in once when first shown.
class UpdateMark extends StatelessWidget {
  const UpdateMark({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) {
    final market = MarketColors.of(context);
    final tile = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * 0.16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: size * 0.35,
                offset: Offset(0, size * 0.12),
              ),
            ],
          ),
          child: RemoteLogo(size: size * 0.68),
        ),
        Positioned(
          right: -size * 0.1,
          bottom: -size * 0.1,
          child: Container(
            width: size * 0.4,
            height: size * 0.4,
            decoration: BoxDecoration(
              color: market.up,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: size * 0.045),
            ),
            child: Icon(
              Icons.arrow_upward_rounded,
              color: Colors.white,
              size: size * 0.24,
            ),
          ),
        ),
      ],
    );
    if (Motion.reduced(context)) return tile;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.scale(scale: 0.7 + 0.3 * t, child: child),
      ),
      child: tile,
    );
  }
}

/// The deep teal ground of the brand, with soft rings and a rising
/// market line behind whatever sits on it.
class UpdateHeroGround extends StatelessWidget {
  const UpdateHeroGround({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: BrandColors.heroGround,
        ),
      ),
      child: CustomPaint(painter: _HeroPainter(), child: child),
    );
  }
}

class _HeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height * 0.46);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final (i, r) in [70.0, 115.0, 165.0, 220.0].indexed) {
      ring.color = Colors.white.withValues(alpha: 0.10 - i * 0.02);
      canvas.drawCircle(centre, r, ring);
    }
    // A glow behind the mark.
    canvas.drawCircle(
      centre,
      120,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: centre, radius: 120)),
    );
    // A rising line across the bottom, as on the splash.
    final points = [0.0, 0.18, 0.12, 0.34, 0.28, 0.5, 0.44, 0.7, 0.62, 0.9];
    final path = Path();
    for (final (i, p) in points.indexed) {
      final x = size.width * i / (points.length - 1);
      final y = size.height * (0.92 - p * 0.28);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = Colors.white.withValues(alpha: 0.06)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white.withValues(alpha: 0.22),
      );
    // A few specks of light.
    final rnd = math.Random(7);
    final speck = Paint()..color = Colors.white.withValues(alpha: 0.18);
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
        rnd.nextDouble() * 1.8 + 0.6,
        speck,
      );
    }
  }

  @override
  bool shouldRepaint(_HeroPainter oldDelegate) => false;
}

/// A frosted pill on the teal ground: "New version 1.2.0".
class UpdatePill extends StatelessWidget {
  const UpdatePill({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome_rounded, size: 15, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Your version 1.0.0 → New version 1.2.0" in a soft panel.
class UpdateVersions extends StatelessWidget {
  const UpdateVersions({required this.current, required this.next, super.key});

  final String? current;
  final String? next;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final market = MarketColors.of(context);

    Widget column(String label, String value, {required bool highlight}) =>
        Expanded(
          child: Column(
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: highlight ? market.up : scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          column(l10n.updateYourVersion, current ?? '—', highlight: false),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: scheme.primary,
            ),
          ),
          column(l10n.updateNewVersion, next ?? '—', highlight: true),
        ],
      ),
    );
  }
}

/// Three short reassurances, each with its own icon.
class UpdatePoints extends StatelessWidget {
  const UpdatePoints({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rows = [
      (Icons.bolt_rounded, l10n.updatePointQuick),
      (Icons.verified_user_rounded, l10n.updatePointSafe),
      (Icons.shop_rounded, l10n.updatePointFree),
    ];
    return Column(
      children: [
        for (final (icon, text) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: scheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The big full-width "Update now".
class UpdateButton extends StatelessWidget {
  const UpdateButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          gradient: const LinearGradient(colors: BrandColors.heroGround),
          boxShadow: [
            BoxShadow(
              color: BrandColors.primary.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
          ),
          onPressed: onPressed,
          // A white disc with the brand's up arrow, echoing the badge on
          // the app's mark above.
          icon: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_upward_rounded,
              size: 16,
              color: BrandColors.primary,
            ),
          ),
          label: Text(label),
        ),
      ),
    );
  }
}
