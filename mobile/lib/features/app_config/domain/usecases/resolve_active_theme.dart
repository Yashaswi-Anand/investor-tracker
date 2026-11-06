import '../entities/app_config.dart';

/// The theme in force at a moment, and the launcher icon that goes with it.
final class ActiveTheme {
  const ActiveTheme({
    required this.spec,
    required this.launcherIcon,
    this.festivalId,
  });

  final ThemeSpec spec;
  final String launcherIcon;

  /// The scheduled theme in force, or null for the base theme.
  final String? festivalId;

  @override
  bool operator ==(Object other) =>
      other is ActiveTheme &&
      other.spec == spec &&
      other.launcherIcon == launcherIcon &&
      other.festivalId == festivalId;

  @override
  int get hashCode => Object.hash(spec, launcherIcon, festivalId);
}

/// Picks the festival theme whose window contains now, laid over the base.
///
/// If windows overlap, the one listed first in the config wins: the admin
/// controls precedence by ordering, which is easier to reason about in a JSON
/// editor than a priority number on every theme.
final class ResolveActiveTheme {
  const ResolveActiveTheme();

  ActiveTheme call(AppConfig config, DateTime now) {
    final festival = config.scheduledThemes
        .where((theme) => theme.isActiveAt(now))
        .firstOrNull;
    if (festival == null) {
      return ActiveTheme(spec: config.theme, launcherIcon: config.launcherIcon);
    }
    return ActiveTheme(
      spec: festival.spec.mergedOver(config.theme),
      launcherIcon: festival.launcherIcon ?? config.launcherIcon,
      festivalId: festival.id,
    );
  }
}
