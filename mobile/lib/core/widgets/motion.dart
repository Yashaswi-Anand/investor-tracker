import 'package:flutter/material.dart';

/// Shared motion: one timing system, so the app moves as one thing.
/// Every effect is a single short play (never a loop), and all of them
/// stand still when the phone asks for reduced motion.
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
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    child: widget.child,
    builder: (context, child) {
      final t = _progress.value;
      return Opacity(
        opacity: t,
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
