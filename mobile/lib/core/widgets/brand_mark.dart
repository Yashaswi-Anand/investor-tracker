import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The brand mark drawn as vectors: three rising candlesticks, the newest
/// and brightest one the fresh listing.
///
/// The same drawing as the app icon and the splash vector, both written by
/// tools/make_icons.py — the geometry below is copied from there, in the
/// same 1024-unit box, so the three never drift apart. Use this where the
/// mark sits on the brand gradient (the splash); everywhere else the app
/// shows the icon tile through RemoteLogo.
class BrandMark extends StatelessWidget {
  const BrandMark({
    required this.height,
    this.lifts = const [0, 0, 0],
    this.glow = 1,
    super.key,
  });

  /// Height of the candles, wick tip to wick tip. The width follows.
  final double height;

  /// How far each candle is raised, in logical pixels, oldest first.
  final List<double> lifts;

  /// Strength of the light behind the newest candle, 0 to 1.
  final double glow;

  static const double aspect = _markW / _markH;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * aspect,
      height: height,
      child: CustomPaint(painter: _BrandMarkPainter(lifts, glow)),
    );
  }
}

// From tools/make_icons.py: (centre x, wick top, wick bottom, body top,
// body bottom), oldest candle first.
const _candles = [
  (308.2, 512.0, 814.4, 579.2, 747.2),
  (512.0, 377.6, 713.6, 444.8, 646.4),
  (715.8, 199.4, 600.3, 266.6, 533.4),
];
const double _bodyW = 123.2;
const double _wickW = 24.6;
const double _bodyR = 24.6;
const double _markX0 = 308.2 - _bodyW / 2;
const double _markY0 = 199.4 - _wickW / 2;
const double _markW = 715.8 + _bodyW / 2 - _markX0;
const double _markH = 814.4 + _wickW / 2 - _markY0;

const _sky = Color(0xFF52B2D5);
const _mist = Color(0xFFA9DCEE);
const _onBrand = Color(0xFFF2F6F7);
// Colour and opacity per candle: faint to bright, as on a chart.
const _inks = [(_sky, 150), (_mist, 225), (_onBrand, 255)];

class _BrandMarkPainter extends CustomPainter {
  _BrandMarkPainter(this.lifts, this.glow);

  final List<double> lifts;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height / _markH;
    Offset at(double x, double y) =>
        Offset((x - _markX0) * s, (y - _markY0) * s);

    if (glow > 0) {
      // A soft light behind the newest candle, like the latest tick lit up.
      final centre = at(715.8, 400);
      final radius = 260 * s;
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(centre, radius, [
            _sky.withValues(alpha: 0.5 * glow.clamp(0, 1)),
            _sky.withValues(alpha: 0),
          ]),
      );
    }

    for (var i = 0; i < _candles.length; i++) {
      final (x, wickTop, wickBottom, bodyTop, bodyBottom) = _candles[i];
      final (colour, alpha) = _inks[i];
      final lift = i < lifts.length ? lifts[i] : 0.0;
      final paint = Paint()..color = colour;

      canvas.save();
      canvas.translate(0, -lift);
      // Each candle on its own layer at its opacity: drawn straight, the
      // translucent wick would show through where it crosses the body.
      canvas.saveLayer(null, Paint()..color = Color.fromARGB(alpha, 0, 0, 0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromPoints(
            at(x - _wickW / 2, wickTop - _wickW / 2),
            at(x + _wickW / 2, wickBottom + _wickW / 2),
          ),
          Radius.circular(_wickW / 2 * s),
        ),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromPoints(
            at(x - _bodyW / 2, bodyTop),
            at(x + _bodyW / 2, bodyBottom),
          ),
          Radius.circular(_bodyR * s),
        ),
        paint,
      );
      canvas.restore();
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BrandMarkPainter old) =>
      old.glow != glow || !_sameLifts(old.lifts, lifts);

  static bool _sameLifts(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
