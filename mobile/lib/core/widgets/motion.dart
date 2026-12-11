import 'dart:async';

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
