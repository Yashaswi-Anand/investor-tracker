import 'package:flutter/material.dart';

/// The website's palette (web/app/globals.css), so the app and the site
/// read as one product. These are the defaults; a remote theme overrides
/// primary and secondary.
abstract final class BrandColors {
  static const Color primary = Color(0xFF0F5D7A);
  static const Color primaryOnDark = Color(0xFF52B2D5);

  static const Color backgroundLight = Color(0xFFF2F6F7);
  static const Color surfaceLight = Color(0xFFFBFDFE);
  static const Color borderLight = Color(0xFFC4DAE2);

  static const Color backgroundDark = Color(0xFF0F1C22);
  static const Color surfaceDark = Color(0xFF1E2B31);
  static const Color borderDark = Color(0xFF2F3C42);

  static const String fontFamily = 'Plus Jakarta Sans';
}
