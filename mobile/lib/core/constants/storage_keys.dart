/// Keys for everything kept in shared preferences.
///
/// Nothing sensitive is stored here. Sign-in tokens are kept by Firebase in
/// the platform keystore, and PANs live in Firestore under the reader's own
/// account, never on the device.
abstract final class StorageKeys {
  /// Last config document that parsed, as JSON.
  static const String cachedConfig = 'config.cached.json';

  /// When [cachedConfig] was fetched, in UTC milliseconds.
  static const String cachedConfigAt = 'config.cached.at';

  static const String onboardingSeen = 'onboarding.seen';

  /// Last IPO list fetched (raw rows, without details), and when.
  static const String cachedIpos = 'ipos.cached.json';
  static const String cachedIposAt = 'ipos.cached.at';

  /// Last headlines fetched, in the website's JSON shape, and when.
  static const String cachedNews = 'news.cached.json';
  static const String cachedNewsAt = 'news.cached.at';

  /// IPO alert choices ({enabled, prefs}), this install's random device id,
  /// and when its push registration was last written.
  static const String notificationSettings = 'notifications.settings';
  static const String notificationDeviceId = 'notifications.device_id';
  static const String notificationSyncFingerprint = 'notifications.sync';
  static const String notificationSyncAt = 'notifications.sync_at';

  /// Light / dark / system, as the reader chose in Settings.
  static const String themeMode = 'settings.theme_mode';

  /// The app's language code as chosen in Settings; absent = the phone's.
  static const String language = 'settings.language';

  /// Ids of announcements already shown once.
  static const String dismissedAnnouncements = 'announcements.dismissed';

  /// The latest version a soft-update prompt was dismissed for, so the
  /// prompt returns only when an even newer version ships.
  static const String softUpdateDismissedFor = 'update.soft.dismissed_for';

  /// The Play versionCode whose in-app (flexible) update was declined, so
  /// Play's dialog returns only for a newer build.
  static const String playUpdateDismissedFor = 'update.play.dismissed_for';

  /// The site owner's "Replace GMP with subscription" switches, page by
  /// page, as Firestore last said them (JSON), so the app opens without
  /// flashing GMP.
  static const String gmpVisibility = 'display.gmp_visibility';

  /// The IPOs the site owner has hidden (slugs), as last read from
  /// Firestore.
  static const String hiddenIpos = 'display.hidden_ipos';

  /// Whether this phone was marked a tester's, so it only gets test ads.
  static const String adTester = 'ads.tester';

  /// The launcher icon last applied, so iOS does not show its system alert
  /// for a change that has already happened.
  static const String launcherIconApplied = 'launcher_icon.applied';
}
