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

  /// IPO Investor's own articles as JSON, served by the website.
  static const String newsApiUrl = String.fromEnvironment(
    'NEWS_API_URL',
    defaultValue: 'https://investor.socialriser.com/api/news',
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

  /// AdMob. Off unless a build says otherwise; the rules are in
  /// lib/features/ads/ad_rules.dart and the steps in ADMOB.md. The app id is
  /// also read by android/app/build.gradle.kts for the manifest.
  static const bool adsEnabled = bool.fromEnvironment('ADMOB_ENABLED');
  static const String admobAppId = String.fromEnvironment('ADMOB_APP_ID');
  static const String admobUnitList = String.fromEnvironment('ADMOB_UNIT_LIST');
  static const String admobUnitDetail = String.fromEnvironment(
    'ADMOB_UNIT_DETAIL',
  );
  static const String admobUnitArticle = String.fromEnvironment(
    'ADMOB_UNIT_ARTICLE',
  );
  static const String admobUnitHomeTop = String.fromEnvironment(
    'ADMOB_UNIT_HOME_TOP',
  );
  static const String admobUnitHomeList = String.fromEnvironment(
    'ADMOB_UNIT_HOME_LIST',
  );
  static const String admobUnitNewsList = String.fromEnvironment(
    'ADMOB_UNIT_NEWS_LIST',
  );
  static const String admobUnitIpoCards = String.fromEnvironment(
    'ADMOB_UNIT_IPO_CARDS',
  );
  static const String admobUnitArticleMiddle = String.fromEnvironment(
    'ADMOB_UNIT_ARTICLE_MIDDLE',
  );
  static const String admobUnitSettingsTop = String.fromEnvironment(
    'ADMOB_UNIT_SETTINGS_TOP',
  );
  static const String admobUnitAlertsTop = String.fromEnvironment(
    'ADMOB_UNIT_ALERTS_TOP',
  );
  static const String admobUnitAlertsList = String.fromEnvironment(
    'ADMOB_UNIT_ALERTS_LIST',
  );
  static const String admobUnitFinancials = String.fromEnvironment(
    'ADMOB_UNIT_FINANCIALS',
  );
  static const String admobUnitDetailEnd = String.fromEnvironment(
    'ADMOB_UNIT_DETAIL_END',
  );
  static const String admobUnitSettings = String.fromEnvironment(
    'ADMOB_UNIT_SETTINGS',
  );
  static const String admobUnitLeave = String.fromEnvironment(
    'ADMOB_UNIT_LEAVE',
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
