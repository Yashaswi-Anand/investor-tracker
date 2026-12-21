import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/brand_colors.dart';
import 'motion.dart';

/// The ground every screen sits on: the theme's background with a few soft
/// "liquid" bubbles of the brand colours drifting slowly behind the
/// translucent (glass) cards and bars. Scaffolds are transparent, so this
/// shows through everywhere.
///
/// Bubbles are radial gradients, not blur filters, so they cost almost
/// nothing to paint; they drift only where decorative motion is allowed.
class LiquidBackground extends ConsumerStatefulWidget {
  const LiquidBackground({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LiquidBackground> createState() => _LiquidBackgroundState();
}

class _LiquidBackgroundState extends ConsumerState<LiquidBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    final moving = Motion.ambient(context, ref);
    if (moving && !_drift.isAnimating) {
      _drift.repeat();
    } else if (!moving && _drift.isAnimating) {
      _drift.stop();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds when the ambient-motion switch flips.
    ref.listen(ambientMotionProvider, (_, _) => _sync());
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final ground = isDark
        ? BrandColors.backgroundDark
        : BrandColors.backgroundLight;
    final strength = isDark ? 0.46 : 0.36;

    return ColoredBox(
      color: ground,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _BubblePainter(
                drift: _drift,
                colors: [
                  scheme.primary.withValues(alpha: strength),
                  scheme.secondary.withValues(alpha: strength * 0.9),
                  scheme.tertiary.withValues(alpha: strength * 0.8),
                  scheme.primary.withValues(alpha: strength * 0.7),
                  scheme.secondary.withValues(alpha: strength * 0.6),
                  scheme.tertiary.withValues(alpha: strength * 0.55),
                ],
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({required this.drift, required this.colors})
    : super(repaint: drift);

  final Animation<double> drift;
  final List<Color> colors;

  // Where each bubble sits (as a fraction of the screen), how big it is
  // (as a fraction of the shorter side), and how far it wanders.
  static const _bubbles = [
    (x: 0.15, y: 0.12, r: 0.75, wander: 0.06),
    (x: 0.92, y: 0.30, r: 0.65, wander: 0.08),
    (x: 0.10, y: 0.68, r: 0.70, wander: 0.07),
    (x: 0.85, y: 0.92, r: 0.80, wander: 0.05),
    // Two smaller droplets that wander further, for a livelier liquid.
    (x: 0.55, y: 0.45, r: 0.40, wander: 0.14),
    (x: 0.35, y: 0.88, r: 0.35, wander: 0.12),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = drift.value * 2 * math.pi;
    final side = size.shortestSide;
    for (final (i, b) in _bubbles.indexed) {
      final phase = t + i * 1.7;
      final center = Offset(
        size.width * (b.x + b.wander * math.sin(phase)),
        size.height * (b.y + b.wander * math.cos(phase * 0.8)),
      );
      final radius = side * b.r * (1 + 0.06 * math.sin(phase * 1.3));
      final color = colors[i % colors.length];
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.colors != colors;
}
