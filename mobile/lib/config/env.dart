/// Build-time configuration.
///
/// Every value arrives through `--dart-define-from-file=env/<flavor>.json`,
/// so no URL, key or flavour switch lives in the app's source. The defaults
/// exist only so tests and a bare `flutter test` compile; they point at
/// production's public endpoints and enable nothing secret.
library;

/// The three build flavours.
enum Flavor { dev, staging, prod }

/// Where the server-driven config is fetched from.
enum ConfigSourceType { rest, firebase }

/// Read-only access to the dart-define values.
abstract final class Env {
  static const String _flavorName = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: 'dev',
  );
  static const String _configSourceName = String.fromEnvironment(
    'CONFIG_SOURCE',
    defaultValue: 'rest',
  );

  /// Display name; differs per flavour so dev and prod can sit side by side.
  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'IPO Investor',
  );

  /// The website. The app's routes mirror its paths, so a deep link this
  /// build has no screen for can open the same path there.
  static const String websiteUrl = String.fromEnvironment(
    'WEBSITE_URL',
    defaultValue: 'https://investor.socialriser.com',
  );

  /// The REST config document, when [configSource] is [ConfigSourceType.rest].
  static const String configUrl = String.fromEnvironment(
    'CONFIG_URL',
    defaultValue: 'https://investor.socialriser.com/app-config.json',
  );

  /// IPO headlines as JSON, served by the website from the publisher's
  /// feed behind a 15-minute cache.
  static const String newsApiUrl = String.fromEnvironment(
    'NEWS_API_URL',
    defaultValue: 'https://investor.socialriser.com/api/news',
  );

  /// The publisher's RSS feed, read directly only when the website is down.
  static const String newsFeedUrl = String.fromEnvironment(
    'NEWS_FEED_URL',
    defaultValue:
        'https://economictimes.indiatimes.com/markets/ipos/fpos/rssfeeds/14655708.cms',
  );

  /// How stale the config may get before it is fetched again. Zero means on
  /// every launch and every return to the foreground — dev only.
  static const int configRefreshMinutes = int.fromEnvironment(
    'CONFIG_REFRESH_MINUTES',
    defaultValue: 60,
  );

  /// Logs every HTTP request. Off in prod: request logs end up in bug reports.
  static const bool httpLogs = bool.fromEnvironment('ENABLE_HTTP_LOGS');

  /// Public, read-only database endpoint — the same values the website ships
  /// to every browser.
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );
  static const String firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String firebaseStorageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const String firebaseAndroidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );
  static const String firebaseAndroidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const String firebaseIosApiKey = String.fromEnvironment(
    'FIREBASE_IOS_API_KEY',
  );
  static const String firebaseIosAppId = String.fromEnvironment(
    'FIREBASE_IOS_APP_ID',
  );
  static const String firebaseIosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
  );

  /// The OAuth web client id Google Sign-In needs on Android to mint an id
  /// token Firebase accepts.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static Flavor get flavor => Flavor.values.firstWhere(
    (flavor) => flavor.name == _flavorName,
    orElse: () => Flavor.dev,
  );

  static ConfigSourceType get configSource =>
      ConfigSourceType.values.firstWhere(
        (source) => source.name == _configSourceName,
        orElse: () => ConfigSourceType.rest,
      );

  static bool get isProduction => flavor == Flavor.prod;
}
