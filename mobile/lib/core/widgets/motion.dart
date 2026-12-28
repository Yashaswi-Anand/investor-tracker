import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether decorative loops may run (the moving chart behind an IPO's
/// headline). Tests turn it off: a loop never settles.
final ambientMotionProvider = Provider<bool>((ref) => true);

/// Shared motion: one timing system, so the app moves as one thing.
/// Effects are single short plays. The one exception is ambient
/// decoration that carries no information (see [ambientMotionProvider]);
/// everything stands still when the phone asks for reduced motion.
abstract final class Motion {
  static const Duration quick = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 520);

  /// Gap between items of a staggered list.
  static const Duration stagger = Duration(milliseconds: 55);

  /// Past this many items, the rest arrive together: a long list should
  /// not make the reader wait for its tail.
  static const int maxStaggered = 8;

  static const Curve enter = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// True when a decorative loop may run here.
  static bool ambient(BuildContext context, WidgetRef ref) =>
      ref.watch(ambientMotionProvider) && !reduced(context);
}

/// [AnimatedSize] that respects reduced motion. Giving AnimatedSize a zero
/// duration makes it throw during layout, so here it is left out instead.
class MotionSize extends StatelessWidget {
  const MotionSize({
    required this.duration,
    required this.child,
    this.curve = Curves.linear,
    this.alignment = Alignment.center,
    super.key,
  });

  final Duration duration;
  final Curve curve;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => Motion.reduced(context)
      ? child
      : AnimatedSize(
          duration: duration,
          curve: curve,
          alignment: alignment,
          child: child,
        );
}

/// Fades and lifts its child into place the first time it is shown.
/// [index] staggers siblings in a list.
class EntranceFade extends StatefulWidget {
  const EntranceFade({
    required this.child,
    this.index = 0,
    this.offset = 24,
    this.duration = Motion.slow,
    super.key,
  });

  final Widget child;
  final int index;

  /// How far below its place the child starts, in logical pixels.
  final double offset;
  final Duration duration;

  @override
  State<EntranceFade> createState() => _EntranceFadeState();
}

class _EntranceFadeState extends State<EntranceFade>
    with SingleTickerProviderStateMixin {
  late final Duration _delay =
      Motion.stagger * widget.index.clamp(0, Motion.maxStaggered);
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _delay + widget.duration,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _delay.inMicroseconds / (_delay + widget.duration).inMicroseconds,
      1,
      curve: Motion.enter,
    ),
  );
  late final ViewportWatch _watch = ViewportWatch(() {
    if (mounted) unawaited(_controller.forward());
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _watch.dispose();
      _controller.value = 1;
      return;
    }
    // Plays when it reaches the screen, not when it is built: a card below
    // the fold used to finish its entrance before anyone scrolled to it.
    _watch.attach(context);
  }

  @override
  void dispose() {
    _watch.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    child: widget.child,
    builder: (context, child) {
      final t = _progress.value;
      // Screen readers still reach a card that has not faded in yet: it
      // waits for the eye, not for the reader.
      return Opacity(
        opacity: t,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * widget.offset),
          child: child,
        ),
      );
    },
  );
}

/// Sinks a little under the finger, so a tap feels physical. Taps pass
/// straight through to the child's own InkWell.
class Pressable extends StatefulWidget {
  const Pressable({required this.child, this.scale = 0.97, super.key});

  final Widget child;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _down && !Motion.reduced(context) ? widget.scale : 1,
      duration: Motion.quick,
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

/// A whole number that counts up to its value when first shown, and
/// glides to a new value when it changes.
class CountUpText extends StatelessWidget {
  const CountUpText({
    required this.value,
    required this.format,
    this.style,
    super.key,
  });

  final int value;
  final String Function(int value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return Text(format(value), style: style);
    return TweenAnimationBuilder<double>(
      // From zero on first show; later changes glide from the old value.
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutQuart,
      builder: (context, shown, _) => Text(format(shown.round()), style: style),
    );
  }
}

/// A dot with a ring breathing out of it: "this one is live".
class PulseDot extends StatefulWidget {
  const PulseDot({
    required this.color,
    required this.moving,
    this.size = 10,
    super.key,
  });

  final Color color;

  /// Breathes only when true (see [Motion.ambient]); still otherwise.
  final bool moving;
  final double size;

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(PulseDot old) {
    super.didUpdateWidget(old);
    if (old.moving != widget.moving) _sync();
  }

  void _sync() {
    if (widget.moving) {
      unawaited(_controller.repeat());
    } else {
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: CustomPaint(painter: _PulsePainter(_controller, widget.color)),
  );
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.pulse, this.color) : super(repaint: pulse);

  final Animation<double> pulse;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final t = pulse.value;
    if (t > 0) {
      canvas.drawCircle(
        center,
        size.width * (0.3 + 0.6 * t),
        Paint()..color = color.withValues(alpha: 0.5 * (1 - t)),
      );
    }
    canvas.drawCircle(center, size.width * 0.34, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.color != color;
}

/// Calls back once, the first time its widget comes into view in the
/// nearest scrollable — when its top edge is 56 px above the bottom of
/// the screen. With no scrollable around it, that is straight after the first
/// frame.
final class ViewportWatch {
  ViewportWatch(this.onVisible);

  final VoidCallback onVisible;
  BuildContext? _context;
  ScrollPosition? _position;
  bool _done = false;

  void attach(BuildContext context) {
    if (_done) return;
    _context = context;
    final position = Scrollable.maybeOf(context)?.position;
    if (!identical(position, _position)) {
      _position?.removeListener(_onScroll);
      _position = position?..addListener(_onScroll);
    }
    _onScroll();
  }

  bool _queued = false;

  /// Measures after the frame the scroll produces: during the scroll
  /// itself the layout still holds the old positions.
  void _onScroll() {
    if (_queued || _done) return;
    _queued = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _queued = false;
        _check();
      })
      ..ensureVisualUpdate();
  }

  void _check() {
    final context = _context;
    if (_done || context == null || !context.mounted) return;
    if (_position == null) return _fire();
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) {
      _onScroll();
      return;
    }
    final top = box.localToGlobal(Offset.zero).dy;
    // In view once its first ~56 px (a card's title row) are on screen.
    if (top < MediaQuery.sizeOf(context).height - 56) _fire();
  }

  void _fire() {
    if (_done) return;
    _done = true;
    _position?.removeListener(_onScroll);
    onVisible();
  }

  void dispose() {
    _done = true;
    _position?.removeListener(_onScroll);
    _position = null;
  }
}

/// Holds the charts under it until this part of the page is scrolled into
/// view, so a chart below the fold draws in front of the reader instead of
/// having finished while still off screen. Read with [RevealOnScroll.of].
class RevealOnScroll extends StatefulWidget {
  const RevealOnScroll({required this.child, super.key});

  final Widget child;

  static final ValueNotifier<bool> _always = ValueNotifier(true);

  /// Whether the nearest [RevealOnScroll] has been seen; always true
  /// without one, so a chart used elsewhere animates as before.
  static ValueListenable<bool> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RevealScope>()?.seen ??
      _always;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll> {
  final ValueNotifier<bool> _seen = ValueNotifier(false);
  late final ViewportWatch _watch = ViewportWatch(() => _seen.value = true);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _watch.dispose();
      _seen.value = true;
      return;
    }
    _watch.attach(context);
  }

  @override
  void dispose() {
    _watch.dispose();
    _seen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _RevealScope(seen: _seen, child: widget.child);
}

class _RevealScope extends InheritedWidget {
  const _RevealScope({required this.seen, required super.child});

  final ValueNotifier<bool> seen;

  @override
  bool updateShouldNotify(_RevealScope old) => !identical(old.seen, seen);
}

/// Builds [builder] with 0 until the surrounding [RevealOnScroll] is seen,
/// then runs it from 0 to 1 once. Straight at 1 with reduced motion.
class GrowIn extends StatelessWidget {
  const GrowIn({
    required this.builder,
    super.key,
    this.delay = 0,
    this.run = 1100,
    this.curve = Curves.easeOutCubic,
  });

  final Widget Function(BuildContext context, double t) builder;

  /// Milliseconds before this one starts, to stagger siblings.
  final double delay;

  /// Milliseconds the growth itself takes.
  final double run;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return builder(context, 1);
    return ValueListenableBuilder<bool>(
      valueListenable: RevealOnScroll.of(context),
      builder: (context, seen, _) => !seen
          ? builder(context, 0)
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: (delay + run).round()),
              curve: Interval(delay / (delay + run), 1, curve: curve),
              builder: (context, t, _) => builder(context, t),
            ),
    );
  }
}
