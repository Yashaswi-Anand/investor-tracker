import 'package:flutter/material.dart';

/// A frosted glass pane: a translucent body that brightens towards the top,
/// a light rim, light catching the top-left corner, and a soft coloured
/// shadow that lifts it off the liquid background.
///
/// No BackdropFilter: these sit in long scrolling lists, and a blur per card
/// costs a lot on mid-range phones for little gain over a background that
/// is already soft. The translucency and sheen carry the effect.
///
/// The caller supplies its own InkWell; it ripples under the sheen.
class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    super.key,
    this.tint,
    this.radius = 22,
    this.sheen = 1,
  });

  final Widget child;

  /// A colour washed faintly into the pane and its shadow, such as an
  /// alert's type colour. Null keeps it neutral.
  final Color? tint;

  final double radius;

  /// How strongly the corner catches the light, 0 to 1. Lower it where the
  /// corner holds a photo.
  final double sheen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final shape = BorderRadius.circular(radius);
    final wash = tint;

    final top = isDark
        ? scheme.surface.withValues(alpha: 0.62)
        : Colors.white.withValues(alpha: 0.78);
    final bottom = isDark
        ? scheme.surface.withValues(alpha: 0.38)
        : Colors.white.withValues(alpha: 0.5);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.32)
                : (wash ?? const Color(0xFF0B3F53)).withValues(
                    alpha: wash == null ? 0.10 : 0.14,
                  ),
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Container(
        foregroundDecoration: sheen <= 0
            ? null
            : BoxDecoration(
                borderRadius: shape,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.center,
                  colors: [
                    Colors.white.withValues(
                      alpha: (isDark ? 0.08 : 0.4) * sheen,
                    ),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
        child: Material(
          type: MaterialType.transparency,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: shape,
            side: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.white.withValues(alpha: 0.92),
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [top, bottom],
              ),
            ),
            child: wash == null
                ? child
                : DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          wash.withValues(alpha: isDark ? 0.14 : 0.08),
                          wash.withValues(alpha: 0),
                        ],
                      ),
                    ),
                    child: child,
                  ),
          ),
        ),
      ),
    );
  }
}
