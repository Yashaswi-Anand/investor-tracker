import 'package:flutter/material.dart';

/// The bottom bar's own icons, drawn for this app rather than taken from
/// the Material set: a house, three rising candles (as on the app's logo)
/// and a folded newspaper.
enum NavGlyph { home, ipos, news }

/// A [NavGlyph] as an outline, or solid with its details cut out when
/// [selected]. Selecting the IPO glyph makes its candles rise in turn.
class NavGlyphIcon extends StatelessWidget {
  const NavGlyphIcon({
    required this.glyph,
    required this.color,
    required this.selected,
    super.key,
    this.size = 26,
    this.animate = true,
  });

  final NavGlyph glyph;
  final Color color;
  final bool selected;
  final double size;

  /// False where motion is reduced: the glyph is drawn at rest.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    Widget paint(double t) => CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(
        glyph: glyph,
        color: color,
        solid: selected,
        rise: t,
      ),
    );
    if (!selected || !animate) return paint(1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => paint(t),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter({
    required this.glyph,
    required this.color,
    required this.solid,
    required this.rise,
  });

  final NavGlyph glyph;
  final Color color;
  final bool solid;

  /// 0 to 1 as a freshly selected glyph settles.
  final double rise;

  static const _stroke = 1.9;

  Paint get _line => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = _stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint get _fill => Paint()..color = color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 24-unit grid, scaled to the icon's size.
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24);
    switch (glyph) {
      case NavGlyph.home:
        _home(canvas);
      case NavGlyph.ipos:
        _candles(canvas);
      case NavGlyph.news:
        _news(canvas);
    }
    canvas.restore();
  }

  void _home(Canvas canvas) {
    final roof = Path()
      ..moveTo(2.8, 11.4)
      ..lineTo(12, 3.7)
      ..lineTo(21.2, 11.4);
    final door = RRect.fromLTRBR(
      10,
      14.2,
      14,
      20.4,
      const Radius.circular(1.6),
    );
    if (solid) {
      final body = Path()
        ..moveTo(12, 5.4)
        ..lineTo(18.6, 10.9)
        ..lineTo(18.6, 18.6)
        ..arcToPoint(
          const Offset(16.8, 20.4),
          radius: const Radius.circular(1.8),
        )
        ..lineTo(7.2, 20.4)
        ..arcToPoint(
          const Offset(5.4, 18.6),
          radius: const Radius.circular(1.8),
        )
        ..lineTo(5.4, 10.9)
        ..close();
      canvas.drawPath(
        Path.combine(PathOperation.difference, body, Path()..addRRect(door)),
        _fill,
      );
    } else {
      final walls = Path()
        ..moveTo(5.4, 9.9)
        ..lineTo(5.4, 18.6)
        ..arcToPoint(
          const Offset(7.2, 20.4),
          radius: const Radius.circular(1.8),
        )
        ..lineTo(16.8, 20.4)
        ..arcToPoint(
          const Offset(18.6, 18.6),
          radius: const Radius.circular(1.8),
        )
        ..lineTo(18.6, 9.9);
      canvas
        ..drawPath(walls, _line)
        ..drawRRect(door, _line);
    }
    canvas.drawPath(roof, _line);
  }

  void _candles(Canvas canvas) {
    // x centre, wick top, body top, body bottom, wick bottom: each candle
    // higher than the one before, as on the logo.
    const candles = [
      (4.4, 11.0, 13.2, 19.0, 21.2),
      (12.0, 6.5, 8.6, 15.2, 18.0),
      (19.6, 2.6, 4.6, 11.0, 13.8),
    ];
    for (final (i, (x, wickTop, top, bottom, wickBottom)) in candles.indexed) {
      // Selected, the candles rise into place one after another.
      final t = ((rise - i * 0.18) / 0.64).clamp(0.0, 1.0);
      final drop = (1 - t) * 5;
      final alpha = 0.25 + 0.75 * t;
      final paintColor = color.withValues(alpha: color.a * alpha);
      final line = _line..color = paintColor;
      final body = RRect.fromLTRBR(
        x - 2.6,
        top + drop,
        x + 2.6,
        bottom + drop,
        const Radius.circular(1.2),
      );
      canvas
        ..drawLine(Offset(x, wickTop + drop), Offset(x, top + drop), line)
        ..drawLine(
          Offset(x, bottom + drop),
          Offset(x, wickBottom + drop),
          line,
        );
      if (solid) {
        canvas.drawRRect(body, _fill..color = paintColor);
      } else {
        canvas.drawRRect(body, line);
      }
    }
  }

  void _news(Canvas canvas) {
    final page = RRect.fromLTRBR(
      3.2,
      4.4,
      17.2,
      20.4,
      const Radius.circular(2.2),
    );
    final tab = Path()
      ..moveTo(17.2, 8.6)
      ..lineTo(19.2, 8.6)
      ..arcToPoint(const Offset(20.8, 10.2), radius: const Radius.circular(1.6))
      ..lineTo(20.8, 18.4)
      ..arcToPoint(const Offset(18.8, 20.4), radius: const Radius.circular(2))
      ..lineTo(16.4, 20.4);
    final photo = RRect.fromLTRBR(
      6.2,
      10.4,
      9.8,
      14,
      const Radius.circular(0.9),
    );
    const lines = [
      (6.2, 7.6, 14.2), // headline
      (11.6, 11.1, 14.2),
      (11.6, 13.3, 14.2),
      (6.2, 16.9, 14.2),
    ];
    if (solid) {
      final details = Path()..addRRect(photo);
      for (final (x1, y, x2) in lines) {
        details.addRRect(
          RRect.fromLTRBR(
            x1 - 0.8,
            y - 0.8,
            x2 + 0.8,
            y + 0.8,
            const Radius.circular(0.8),
          ),
        );
      }
      canvas
        ..drawPath(
          Path.combine(
            PathOperation.difference,
            Path()..addRRect(page),
            details,
          ),
          _fill,
        )
        ..drawPath(tab, _line);
    } else {
      canvas
        ..drawRRect(page, _line)
        ..drawPath(tab, _line)
        ..drawRRect(photo, _line..strokeWidth = 1.5);
      final thin = _line..strokeWidth = 1.6;
      for (final (x1, y, x2) in lines) {
        canvas.drawLine(Offset(x1, y), Offset(x2, y), thin);
      }
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph ||
      old.color != color ||
      old.solid != solid ||
      old.rise != rise;
}
