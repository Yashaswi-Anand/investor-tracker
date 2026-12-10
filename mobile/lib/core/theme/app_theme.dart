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
    scheme = isDark
        // A brand colour chosen for a light ground is usually too dark to
        // read on a dark one, so dark mode keeps the seed's own light tone —
        // what the website's dark theme does too.
        ? scheme.copyWith(
            primary: custom ? null : BrandColors.primaryOnDark,
            secondary: secondary,
            surface: custom ? null : BrandColors.surfaceDark,
          )
        : scheme.copyWith(
            primary: seed,
            secondary: secondary,
            surface: custom ? null : BrandColors.surfaceLight,
          );

    final background = custom
        ? scheme.surfaceContainerLowest
        : (isDark ? BrandColors.backgroundDark : BrandColors.backgroundLight);
    final border = isDark ? BrandColors.borderDark : BrandColors.borderLight;

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
    );

    return base.copyWith(
      textTheme: _textTheme(
        spec.fontFamily ?? BrandColors.fontFamily,
        base.textTheme,
        remoteFonts: remoteFonts,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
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
