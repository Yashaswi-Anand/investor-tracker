/// App-wide constants that are not configuration.
///
/// Anything an operator might want to change without a release belongs in
/// the remote config instead; these are the values the code is built around.
abstract final class AppConstants {
  /// The Remote Config parameter that holds the whole config document.
  static const String remoteConfigKey = 'app_config';

  /// Shipped defaults, used until a server has answered once.
  static const String bundledConfigAsset = 'assets/config/default_config.json';

  /// The logo shown before, and instead of, a remote one.
  static const String fallbackLogoAsset = 'assets/images/logo.png';

  /// The highest config schema this build understands. A newer one is still
  /// read — unknown fields are ignored — but the number is kept for logging.
  static const int supportedConfigSchema = 1;

  /// Generous on purpose: on a real Indian mobile or broadband connection
  /// the first TLS handshake to a new host was measured past 10 seconds,
  /// and a request that would have succeeded must not be cut off.
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 25);

  /// Retries for idempotent requests. Two is enough to ride out a dropped
  /// mobile connection without turning one failure into a long wait.
  static const int maxRetries = 2;
  static const Duration retryBaseDelay = Duration(milliseconds: 400);

  /// How often scheduled content (banners, festival themes, announcements)
  /// is re-checked, so a Diwali banner appears at midnight without a restart.
  static const Duration scheduleTick = Duration(minutes: 1);

  static const Duration bannerAutoAdvance = Duration(seconds: 5);
  static const Duration bannerTransition = Duration(milliseconds: 350);
  static const double bannerAspectRatio = 16 / 7;

  /// The launcher icon used when the config names none, or one this build
  /// does not ship.
  static const String defaultLauncherIcon = 'default';

  /// Launcher icons bundled with this build. Must match the activity-aliases
  /// in android/app/src/main/AndroidManifest.xml and the alternate icon sets
  /// in ios/Runner/Assets.xcassets: an icon cannot be downloaded, only chosen.
  static const Set<String> bundledLauncherIcons = {
    'default',
    'diwali',
    'newyear',
  };

  /// Method channel shared with MainActivity.kt and AppDelegate.swift.
  static const String launcherIconChannel =
      'com.socialriser.investor/launcher_icon';

  static const double contentMaxWidth = 720;
  static const double tabletBreakpoint = 600;
}
