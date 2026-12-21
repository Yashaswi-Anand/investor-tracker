import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';

import '../theme/brand_colors.dart';
import 'motion.dart';
import 'nav_glyphs.dart';

class NavItem {
  const NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.glyph,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// The app's own drawn icon, used in place of [icon] and [selectedIcon].
  final NavGlyph? glyph;
}

/// A floating glass bar whose glowing pill slides from tab to tab like a
/// drop of liquid, stretching mid-way and settling with a little spring,
/// with the chosen icon filling in and bouncing as it arrives.
///
/// Wrap the screens it serves in [NavBarAutoHide] to have it slip away
/// while the reader scrolls down a page and come back as they scroll up.
class AnimatedNavBar extends StatelessWidget {
  const AnimatedNavBar({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
    this.visibility,
  });

  final List<NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// 1 shown, 0 tucked away below the screen. Null is always shown.
  final Animation<double>? visibility;

  static const double _height = 68;
  static const double _inset = 6;
  static const double _radius = 30;

  @override
  Widget build(BuildContext context) {
    final bar = _bar(context);
    final shown = visibility;
    if (shown == null) return bar;
    // Slides down off the screen; the page already runs on beneath it.
    return AnimatedBuilder(
      animation: shown,
      child: bar,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(shown.value);
        return FractionalTranslation(
          // No fade: an opacity over the bar's blur is not something the
          // Impeller renderer can draw, and the slide alone reads cleanly.
          translation: Offset(0, 1.1 * (1 - t)),
          child: child,
        );
      },
    );
  }

  Widget _bar(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final reduced = Motion.reduced(context);
    final shape = BorderRadius.circular(_radius);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: DecoratedBox(
        // Lifted off the page by a soft brand-coloured glow.
        decoration: BoxDecoration(
          borderRadius: shape,
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.55)
                  : const Color(0xFF0B3F53).withValues(alpha: 0.22),
              blurRadius: 30,
              spreadRadius: -6,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: shape,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              height: _height,
              // Light across the top edge, as on a pane of glass.
              foregroundDecoration: BoxDecoration(
                borderRadius: shape,
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.9),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    Colors.white.withValues(alpha: isDark ? 0.07 : 0.45),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [
                          scheme.surface.withValues(alpha: 0.72),
                          scheme.surface.withValues(alpha: 0.5),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.8),
                          Colors.white.withValues(alpha: 0.55),
                        ],
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final slot = constraints.maxWidth / items.length;
                  return Stack(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: selectedIndex.toDouble()),
                        duration: reduced ? Duration.zero : Motion.slow,
                        curve: Motion.spring,
                        builder: (context, position, _) =>
                            _pill(scheme, slot, position),
                      ),
                      Row(
                        children: [
                          for (final (index, item) in items.indexed)
                            Expanded(
                              child: _NavButton(
                                item: item,
                                selected: index == selectedIndex,
                                reduced: reduced,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  onSelected(index);
                                },
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The pill at [position] (a tab index, fractional while it moves). It
  /// stretches the further it is from any tab, so it reads as liquid
  /// pulling across rather than a block sliding.
  Widget _pill(ColorScheme scheme, double slot, double position) {
    final between = (position - position.round()).abs(); // 0 to 0.5
    final stretch = between * slot * 0.7;
    final width = slot - _inset * 2 + stretch;
    final left = (slot * position + _inset - stretch / 2).clamp(
      _inset,
      slot * items.length - _inset - width,
    );
    return Positioned(
      left: left,
      width: width,
      top: _inset,
      bottom: _inset,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius - _inset),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: BrandColors.gradient(scheme),
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.4),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        // A highlight along the pill's top, so it reads as a glossy bead.
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius - _inset),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [
                Colors.white.withValues(alpha: 0.3),
                Colors.white.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.reduced,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final bool reduced;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    final duration = reduced ? Duration.zero : Motion.medium;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSlide(
              // The chosen icon lifts a touch, making room for its label.
              offset: selected ? const Offset(0, -0.06) : Offset.zero,
              duration: duration,
              curve: Motion.enter,
              child: AnimatedScale(
                scale: selected ? 1.14 : 1,
                duration: reduced ? Duration.zero : Motion.slow,
                curve: Curves.elasticOut,
                child: AnimatedSwitcher(
                  duration: duration,
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: switch (item.glyph) {
                    final glyph? => NavGlyphIcon(
                      key: ValueKey(selected),
                      glyph: glyph,
                      color: color,
                      selected: selected,
                      animate: !reduced,
                    ),
                    null => Icon(
                      selected ? item.selectedIcon : item.icon,
                      key: ValueKey(selected),
                      color: color,
                      size: 24,
                    ),
                  },
                ),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: duration,
              style: (theme.textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: selected ? 0.3 : 0.2,
              ),
              child: Text(item.label, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hides the nav bar while the reader scrolls down a page and brings it
/// back the moment they scroll up, reach the top, or pull to refresh.
///
/// Only vertical scrolling counts: swiping a carousel leaves the bar alone.
/// Small movements are ignored so a resting thumb does not flicker it.
class NavBarAutoHide extends StatefulWidget {
  const NavBarAutoHide({required this.builder, required this.child, super.key});

  /// Builds the bar from its visibility, 1 shown and 0 hidden.
  final Widget Function(BuildContext context, Animation<double> visibility)
  builder;

  /// The screens the bar serves.
  final Widget child;

  @override
  State<NavBarAutoHide> createState() => NavBarAutoHideState();
}

class NavBarAutoHideState extends State<NavBarAutoHide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _visibility = AnimationController(
    vsync: this,
    duration: Motion.medium,
    value: 1,
  );

  /// How far the reader has scrolled in one direction since it last changed.
  double _travel = 0;

  static const double _threshold = 24;

  void show() => _set(true);

  void _set(bool shown) {
    final reduced = Motion.reduced(context);
    if (shown) {
      if (_visibility.value == 1 && !_visibility.isAnimating) return;
      reduced ? _visibility.value = 1 : _visibility.forward();
    } else {
      if (_visibility.value == 0 && !_visibility.isAnimating) return;
      reduced ? _visibility.value = 0 : _visibility.reverse();
    }
  }

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;
    // At (or pulled past) the top, the bar is always there.
    if (metrics.pixels <= metrics.minScrollExtent + 8) {
      _travel = 0;
      _set(true);
      return false;
    }
    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      // Restart the count whenever the direction changes.
      if (delta.sign != _travel.sign) _travel = 0;
      _travel += delta;
      if (_travel > _threshold) {
        _set(false);
      } else if (_travel < -_threshold) {
        _set(true);
      }
    } else if (notification is UserScrollNotification &&
        notification.direction == ScrollDirection.forward) {
      _set(true);
    }
    return false;
  }

  @override
  void dispose() {
    _visibility.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // The page runs on under the floating bar, so its glass shows the
    // content rather than a band of plain background around it.
    extendBody: true,
    body: NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.child,
    ),
    bottomNavigationBar: widget.builder(context, _visibility),
  );
}
