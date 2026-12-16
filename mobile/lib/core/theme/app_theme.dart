import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/app_config/domain/entities/theme_spec.dart';
import 'brand_colors.dart';

/// Builds Material themes from a [ThemeSpec].
abstract final class AppTheme {
  static ThemeData light(ThemeSpec spec, {bool remoteFonts = true}) =>
      _build(spec, Brightness.light, remoteFonts: remoteFonts);

  static ThemeData dark(ThemeSpec spec, {bool remoteFonts = true}) =>
      _build(spec, Brightness.dark, remoteFonts: remoteFonts);

  static ThemeMode mode(ThemeSpec spec) => switch (spec.preference) {
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
    ThemePreference.system || null => ThemeMode.system,
  };

  static ThemeData _build(
    ThemeSpec spec,
    Brightness brightness, {
    required bool remoteFonts,
  }) {
    final isDark = brightness == Brightness.dark;
    final custom = spec.primaryArgb != null;
    final seed = custom ? Color(spec.primaryArgb!) : BrandColors.primary;
    final secondary = spec.secondaryArgb == null
        ? null
        : Color(spec.secondaryArgb!);

    var scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    // Surfaces stay the brand's clean neutrals whatever the seed: a seeded
    // surface is tinted by it, which read muddy, and a festival theme
    // should recolour the accent, not the paper.
    final surfaces = isDark
        ? (
            surface: BrandColors.surfaceDark,
            low: const Color(0xFF16242A),
            container: const Color(0xFF223036),
            high: const Color(0xFF26353C),
            highest: const Color(0xFF2B3B42),
          )
        : (
            surface: BrandColors.surfaceLight,
            low: const Color(0xFFF7FAFB),
            container: const Color(0xFFEEF4F6),
            high: const Color(0xFFE7EFF2),
            highest: const Color(0xFFE0EAEE),
          );
    scheme = scheme.copyWith(
      // A brand colour chosen for a light ground is usually too dark to
      // read on a dark one, so dark mode keeps the seed's own light tone —
      // what the website's dark theme does too.
      primary: isDark ? (custom ? null : BrandColors.primaryOnDark) : seed,
      secondary: secondary ?? (custom ? null : BrandColors.secondary),
      surface: surfaces.surface,
      surfaceContainerLowest: isDark
          ? BrandColors.backgroundDark
          : BrandColors.surfaceLight,
      surfaceContainerLow: surfaces.low,
      surfaceContainer: surfaces.container,
      surfaceContainerHigh: surfaces.high,
      surfaceContainerHighest: surfaces.highest,
      outlineVariant: isDark ? BrandColors.borderDark : BrandColors.borderLight,
    );

    final background = isDark
        ? BrandColors.backgroundDark
        : BrandColors.backgroundLight;
    final border = isDark ? BrandColors.borderDark : BrandColors.borderLight;

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
    );

    final textTheme = _textTheme(
      spec.fontFamily ?? BrandColors.fontFamily,
      base.textTheme,
      remoteFonts: remoteFonts,
    );
    // Button labels in the brand face too: a bare TextStyle here would
    // drop the family and print them in the platform font.
    final buttonText = textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
      ),
      // Cards float a little on light grounds (a soft blue-grey shadow)
      // and are edged on dark ones, where a shadow does not show.
      cardTheme: CardThemeData(
        elevation: isDark ? 0 : 1.5,
        shadowColor: const Color(0xFF0B3F53).withValues(alpha: 0.12),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isDark ? border : border.withValues(alpha: 0.7),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      // New screens slide in from the side while the old one fades back.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// The configured Google Font, or the platform font if the family is
  /// unknown or fetching is off. An unknown family throws inside
  /// google_fonts, and a typo in the admin panel must not take the app down.
  static TextTheme _textTheme(
    String family,
    TextTheme base, {
    required bool remoteFonts,
  }) {
    if (!remoteFonts) return base;
    try {
      return GoogleFonts.getTextTheme(family, base);
    } on Object catch (error) {
      debugPrint('Font "$family" unavailable, using the default: $error');
      return base;
    }
  }
}
