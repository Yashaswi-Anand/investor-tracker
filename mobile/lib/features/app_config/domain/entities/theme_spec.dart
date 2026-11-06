import '../../../../core/utils/time_window.dart';

/// Which brightness the app should use.
enum ThemePreference { system, light, dark }

/// How the app should look. Every field is optional: a missing one falls
/// back to the base theme, and the base theme's missing ones to the brand
/// defaults in `BrandColors`.
///
/// Colours are ARGB integers rather than Flutter `Color`s so the domain
/// layer does not import Flutter.
final class ThemeSpec {
  const ThemeSpec({
    this.primaryArgb,
    this.secondaryArgb,
    this.fontFamily,
    this.preference,
  });

  final int? primaryArgb;
  final int? secondaryArgb;

  /// A Google Fonts family name, e.g. "Plus Jakarta Sans".
  final String? fontFamily;
  final ThemePreference? preference;

  /// This spec with any gap filled from [base].
  ThemeSpec mergedOver(ThemeSpec base) => ThemeSpec(
    primaryArgb: primaryArgb ?? base.primaryArgb,
    secondaryArgb: secondaryArgb ?? base.secondaryArgb,
    fontFamily: fontFamily ?? base.fontFamily,
    preference: preference ?? base.preference,
  );

  @override
  bool operator ==(Object other) =>
      other is ThemeSpec &&
      other.primaryArgb == primaryArgb &&
      other.secondaryArgb == secondaryArgb &&
      other.fontFamily == fontFamily &&
      other.preference == preference;

  @override
  int get hashCode =>
      Object.hash(primaryArgb, secondaryArgb, fontFamily, preference);
}

/// A theme that applies only inside a date window: Diwali, Eid, a sale.
final class ScheduledTheme {
  const ScheduledTheme({
    required this.id,
    required this.spec,
    this.start,
    this.end,
    this.launcherIcon,
  });

  final String id;
  final ThemeSpec spec;
  final DateTime? start;
  final DateTime? end;

  /// A bundled launcher icon to switch to while this theme is active.
  final String? launcherIcon;

  bool isActiveAt(DateTime now) => isWithinWindow(now, start: start, end: end);
}
