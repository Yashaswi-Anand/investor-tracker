import 'package:flutter/material.dart';

/// The website's palette (web/app/globals.css), so the app and the site
/// read as one product. These are the defaults; a remote theme overrides
/// primary and secondary.
abstract final class BrandColors {
  static const Color primary = Color(0xFF0F5D7A);
  static const Color primaryOnDark = Color(0xFF52B2D5);
  static const Color secondary = Color(0xFF2E728B);

  static const Color backgroundLight = Color(0xFFF2F6F7);
  static const Color surfaceLight = Color(0xFFFBFDFE);
  static const Color borderLight = Color(0xFFC4DAE2);

  static const Color backgroundDark = Color(0xFF0F1C22);
  static const Color surfaceDark = Color(0xFF1E2B31);
  static const Color borderDark = Color(0xFF2F3C42);

  /// The deep teal ground behind headline cards (the IPO hero, the
  /// featured slide), under white text.
  static const List<Color> heroGround = [
    Color(0xFF0B3F53),
    Color(0xFF0F5D7A),
    Color(0xFF2E728B),
  ];

  static const String fontFamily = 'Plus Jakarta Sans';

  /// The accent as a two-stop gradient: the primary, then a brighter,
  /// slightly bluer step of it (a darker one on dark grounds, where the
  /// primary is already light). Follows a remote theme's primary.
  static List<Color> gradient(ColorScheme scheme) {
    final start = HSLColor.fromColor(scheme.primary);
    final light = start.lightness < 0.5;
    final end = start
        .withHue((start.hue + 18) % 360)
        .withLightness(
          (start.lightness + (light ? 0.14 : -0.1)).clamp(0.0, 1.0),
        );
    return [scheme.primary, end.toColor()];
  }
}

/// Gains, losses and cautions, as on the website. Separate from the brand
/// accent, so a festival theme recolouring the app never makes a loss look
/// like a gain.
final class MarketColors {
  const MarketColors._(this.up, this.down, this.warn);

  factory MarketColors.of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  static const MarketColors _light = MarketColors._(
    Color(0xFF0E7048),
    Color(0xFFC0442C),
    Color(0xFF7A5C00),
  );
  static const MarketColors _dark = MarketColors._(
    Color(0xFF26BD81),
    Color(0xFFEF8A73),
    Color(0xFFE2B93B),
  );

  final Color up;
  final Color down;
  final Color warn;

  /// Up for positive, down for negative, null for flat or unknown.
  Color? forSign(num? value) =>
      value == null || value == 0 ? null : (value > 0 ? up : down);
}
