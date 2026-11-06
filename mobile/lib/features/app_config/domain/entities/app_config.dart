import 'announcement.dart';
import 'app_banner.dart';
import 'onboarding_slide.dart';
import 'theme_spec.dart';
import 'update_policy.dart';

export 'announcement.dart';
export 'app_banner.dart';
export 'onboarding_slide.dart';
export 'theme_spec.dart';
export 'update_policy.dart';

/// Where the config in hand came from.
enum ConfigOrigin {
  /// Fetched from the server during this session.
  remote,

  /// The last server copy, read from the device.
  cache,

  /// Shipped inside the app; no server has answered yet.
  bundled,
}

/// Everything about the app that can change without a release.
final class AppConfig {
  const AppConfig({
    this.schemaVersion = 1,
    this.logoUrl,
    this.splashImageUrl,
    this.theme = const ThemeSpec(),
    this.scheduledThemes = const [],
    this.launcherIcon = 'default',
    this.banners = const [],
    this.featureFlags = const {},
    this.update = const UpdatePolicy(),
    this.maintenance = const MaintenanceInfo(),
    this.announcement,
    this.texts = const {},
    this.onboarding = const [],
    this.homeSections = const [],
    this.origin = ConfigOrigin.bundled,
    this.fetchedAt,
  });

  /// Used only if even the bundled asset cannot be read.
  static const AppConfig fallback = AppConfig();

  final int schemaVersion;
  final String? logoUrl;
  final String? splashImageUrl;
  final ThemeSpec theme;
  final List<ScheduledTheme> scheduledThemes;

  /// The launcher icon outside any festival window.
  final String launcherIcon;
  final List<AppBanner> banners;
  final Map<String, bool> featureFlags;
  final UpdatePolicy update;
  final MaintenanceInfo maintenance;
  final Announcement? announcement;

  /// Remote text overrides: language code → key → text.
  final Map<String, Map<String, String>> texts;
  final List<OnboardingSlide> onboarding;
  final List<HomeSection> homeSections;
  final ConfigOrigin origin;
  final DateTime? fetchedAt;

  bool flag(String name, {bool orElse = false}) => featureFlags[name] ?? orElse;

  /// The server's text for [key] in [languageCode], if it set one.
  String? text(String languageCode, String key) => texts[languageCode]?[key];
}
