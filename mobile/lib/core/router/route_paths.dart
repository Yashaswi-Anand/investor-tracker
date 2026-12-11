/// Paths the app draws itself.
///
/// They mirror the website's paths on purpose: a banner, notification or
/// shared link carries the same URL for both, and a path the app has no
/// screen for yet opens on the website instead of failing.
abstract final class RoutePaths {
  static const String home = '/';
  static const String onboarding = '/onboarding';
  static const String ipos = '/ipo';
  static const String news = '/news';
  static const String settings = '/settings';
  static const String notificationHistory = '/notifications';

  /// Old address of the settings screen; still opens it.
  static const String notificationSettings = '/settings/notifications';

  static String ipoDetail(String slug) => '/ipo/${Uri.encodeComponent(slug)}';

  static String newsArticle(String slug) =>
      '/news/${Uri.encodeComponent(slug)}';

  static final List<RegExp> _native = [
    RegExp(r'^/$'),
    RegExp(r'^/onboarding$'),
    RegExp(r'^/ipo$'),
    RegExp(r'^/ipo/[^/]+$'),
    RegExp(r'^/news$'),
    RegExp(r'^/news/[^/]+$'),
    RegExp(r'^/settings$'),
    RegExp(r'^/settings/notifications$'),
    RegExp(r'^/notifications$'),
  ];

  /// Whether this build has a screen for [path].
  static bool isNative(String path) {
    final normalised = path.length > 1 && path.endsWith('/')
        ? path.substring(0, path.length - 1)
        : path;
    return _native.any((pattern) => pattern.hasMatch(normalised));
  }
}
