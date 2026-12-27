/// Whether an ad may appear, as plain functions: the app's copy of the idea
/// in web/lib/ads.js. Each of these alone keeps ads off:
///
///   1. ADMOB_ENABLED must be true in the build's env file
///   2. a real AdMob app id and unit id, never Google's sample ones in prod
///   3. `show_ads` must be true in the server's app-config.json, so ads can
///      be switched off for everyone without a release
///   4. the slot must sit on one of the three screens in [AdPlacement]
///   5. where Google requires consent, the reader must have given it
///      (asked by Google's own form; see ad_service.dart)
///
/// See ADMOB.md before switching anything on.
library;

/// The only places an ad may appear. Adding one is a decision, not a detail:
/// never on settings, alerts, onboarding, error screens or beside a button.
enum AdPlacement {
  /// After the last card of the IPO list.
  ipoList,

  /// Between two sections of an IPO's page.
  ipoDetail,

  /// Under a news article's text.
  article,
}

/// Google's sample publisher. Its ads are always test ads and pay nothing.
const String _samplePublisher = '3940256099942544';

final RegExp _appId = RegExp(r'^ca-app-pub-\d{16}~\d{10}$');
final RegExp _unitId = RegExp(r'^ca-app-pub-\d{16}/\d{10}$');

final class AdSettings {
  const AdSettings({
    required this.enabled,
    required this.isProduction,
    required this.appId,
    required this.units,
  });

  final bool enabled;
  final bool isProduction;
  final String appId;
  final Map<AdPlacement, String> units;

  /// Showing Google's sample ads (dev and staging only).
  bool get isSample => appId.contains(_samplePublisher);

  /// The unit to request for [placement], or null for no ad there.
  String? unitFor(AdPlacement placement, {required bool allowedByServer}) {
    if (!enabled || !allowedByServer) return null;
    final unit = units[placement] ?? '';
    if (!_appId.hasMatch(appId) || !_unitId.hasMatch(unit)) return null;
    // Sample ads never reach readers.
    if (isProduction &&
        (isSample ||
            unit.contains(_samplePublisher) ||
            unit.contains('0000000000000000'))) {
      return null;
    }
    return unit;
  }
}
