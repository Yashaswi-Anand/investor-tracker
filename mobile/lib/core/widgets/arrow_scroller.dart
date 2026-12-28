import 'dart:async';

import 'package:flutter/material.dart';

import 'motion.dart';

/// A row that scrolls sideways with a round arrow at each end. An arrow
/// shows only while there is more to see that way, and slides the row
/// most of a screen along when tapped, so people can tell the row moves
/// and can move it without swiping.
class ArrowScroller extends StatefulWidget {
  const ArrowScroller({
    required this.child,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  /// The row's content, laid out at its natural width.
  final Widget child;

  /// Padding inside the scrolling area.
  final EdgeInsetsGeometry padding;

  @override
  State<ArrowScroller> createState() => _ArrowScrollerState();
}

class _ArrowScrollerState extends State<ArrowScroller> {
  final ScrollController _scroll = ScrollController();
  bool _canLeft = false;
  bool _canRight = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_update)
      ..dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    final left = position.pixels > 1;
    final right = position.pixels < position.maxScrollExtent - 1;
    if (left != _canLeft || right != _canRight) {
      setState(() {
        _canLeft = left;
        _canRight = right;
      });
    }
  }

  void _nudge(int direction) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final target =
        (position.pixels + direction * position.viewportDimension * 0.7).clamp(
          0.0,
          position.maxScrollExtent,
        );
    // Not animateTo with no duration: Flutter throws on that and the row
    // stays where it is.
    if (Motion.reduced(context)) {
      _scroll.jumpTo(target);
      return;
    }
    unawaited(
      _scroll.animateTo(target, duration: Motion.slow, curve: Motion.enter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    return Row(
      children: [
        _Arrow(
          icon: Icons.chevron_left_rounded,
          visible: _canLeft,
          tooltip: labels.previousPageTooltip,
          onTap: () => _nudge(-1),
        ),
        Expanded(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (_) {
              _update();
              return false;
            },
            child: SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
        _Arrow(
          icon: Icons.chevron_right_rounded,
          visible: _canRight,
          tooltip: labels.nextPageTooltip,
          onTap: () => _nudge(1),
        ),
      ],
    );
  }
}

/// Keeps the chosen item of an [ArrowScroller] in full view: when [selected]
/// turns true, the row slides until the item is in the middle, or as near to
/// it as the row's ends allow. Only the row moves, never the page around it.
class RevealWhenSelected extends StatefulWidget {
  const RevealWhenSelected({
    required this.selected,
    required this.child,
    super.key,
  });

  final bool selected;
  final Widget child;

  @override
  State<RevealWhenSelected> createState() => _RevealWhenSelectedState();
}

class _RevealWhenSelectedState extends State<RevealWhenSelected> {
  @override
  void initState() {
    super.initState();
    if (widget.selected) _schedule();
  }

  @override
  void didUpdateWidget(RevealWhenSelected oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) _schedule();
  }

  void _schedule() => WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_reveal());
  });

  Future<void> _reveal() async {
    await _slide(Motion.medium);
    // Sliding can bring in an arrow, which takes room from the row and would
    // cut the item at its end again. By now the arrow is there: settle once
    // more against the room that is left.
    if (!mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    await _slide(Motion.quick);
  }

  Future<void> _slide(Duration duration) async {
    if (!mounted || !widget.selected) return;
    final box = context.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (box == null || !box.attached || position == null) return;
    // A finger on the row wins.
    if (position.isScrollingNotifier.value) return;
    await position.ensureVisible(
      box,
      alignment: 0.5,
      duration: Motion.reduced(context) ? Duration.zero : duration,
      curve: Motion.enter,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A round arrow at one end of an [ArrowScroller]; folds away when there is
/// nothing more that way.
class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.icon,
    required this.visible,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final bool visible;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MotionSize(
      duration: Motion.quick,
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        duration: Motion.reduced(context) ? Duration.zero : Motion.quick,
        opacity: visible ? 1 : 0,
        child: visible
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Tooltip(
                  message: tooltip,
                  child: Material(
                    color: scheme.surface,
                    shape: const CircleBorder(),
                    elevation: 2,
                    shadowColor: scheme.shadow.withValues(alpha: 0.3),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onTap,
                      child: SizedBox.square(
                        dimension: 32,
                        child: Icon(icon, size: 22, color: scheme.primary),
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox(height: 32),
      ),
    );
  }
}
