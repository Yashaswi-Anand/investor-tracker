/// Paths the app draws itself.
///
/// They mirror the website's paths on purpose: a banner or notification
/// can carry the same link for both, and a path the app has no screen for
/// yet opens on the website instead of failing.
abstract final class RoutePaths {
  static const String home = '/';
  static const String onboarding = '/onboarding';

  static final List<RegExp> _native = [
    RegExp(r'^/$'),
    RegExp(r'^/onboarding$'),
  ];

  /// Whether this build has a screen for [path].
  static bool isNative(String path) {
    final normalised = path.length > 1 && path.endsWith('/')
        ? path.substring(0, path.length - 1)
        : path;
    return _native.any((pattern) => pattern.hasMatch(normalised));
  }
}
