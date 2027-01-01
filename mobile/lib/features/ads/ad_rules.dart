/// Whether an ad may appear, as plain functions: the app's copy of the idea
/// in web/lib/ads.js. Each of these alone keeps ads off:
///
///   1. ADMOB_ENABLED must be true in the build's env file
///   2. a real AdMob app id and unit id, never Google's sample ones in prod
///   3. `show_ads` must be true in the server's app-config.json, so ads can
///      be switched off for everyone without a release
///   4. the slot must be one of those in [AdPlacement]
///   5. where Google requires consent, the reader must have given it
///      (asked by Google's own form; see ad_service.dart)
///
/// A tester's phone goes through the same gates and then gets Google's test
/// ad in place of the real one, so nobody on the team can view or tap a real
/// ad by mistake. Google closes AdMob accounts for that.
///
/// See ADMOB.md before switching anything on.
library;

/// The kinds of ad the app shows.
enum AdFormat {
  /// Google's own box, sized to the screen's width.
  banner('ca-app-pub-3940256099942544/9214589741'),

  /// Drawn by the app at a card's height, with a video in it.
  video('ca-app-pub-3940256099942544/1044960115'),

  /// The same, with the video above the words; a little taller.
  wideVideo('ca-app-pub-3940256099942544/1044960115'),

  /// Covers the screen until closed.
  fullScreen('ca-app-pub-3940256099942544/1033173712');

  const AdFormat(this.testUnit);

  /// Google's published unit for this kind; it only ever serves test ads.
  final String testUnit;

  bool get isVideo => this == video || this == wideVideo;
}

/// The only places an ad may appear. Adding one is a decision, not a detail:
/// never in an alert itself, on onboarding, error or empty screens, or beside a
/// button. Settings and the list of past alerts have theirs at the owner's
/// request (31 Dec 2026, 1 Jan 2027).
enum AdPlacement {
  /// On Home, above the "Live and upcoming" heading.
  homeTop(AdFormat.wideVideo),

  /// Inside Home's "Live and upcoming" cards.
  homeList(AdFormat.wideVideo),

  /// Between the News page's cards.
  newsList(AdFormat.video),

  /// Between the IPO list's cards.
  ipoCards(AdFormat.video),

  /// Inside the text of a long news article.
  articleMiddle(AdFormat.video),

  /// Between two sections of Settings.
  settings(AdFormat.video),

  /// At the top of Settings.
  settingsTop(AdFormat.banner),

  /// On the list of past alerts, above the first.
  alertsTop(AdFormat.banner),

  /// Between the cards of that list.
  alertsList(AdFormat.video),

  /// On an IPO's page, after its financials.
  ipoFinancials(AdFormat.video),

  /// The last thing on an IPO's page.
  ipoEnd(AdFormat.video),

  /// Going back from an IPO's page; see leave_ad.dart.
  ipoLeave(AdFormat.fullScreen),

  /// After the last card of the IPO list.
  ipoList(AdFormat.banner),

  /// Between two sections of an IPO's page.
  ipoDetail(AdFormat.banner),

  /// Under a news article's text.
  article(AdFormat.banner);

  const AdPlacement(this.format);

  final AdFormat format;
}

/// Cards on Home before the ad inside its list.
const int homeCardsBeforeAd = 3;

/// Cards between two ads on the News page, in the IPO list and among alerts.
const int cardsBetweenAds = 4;

/// Ads in one such list. Each keeps its video in memory once seen, and the
/// IPO list is hundreds of cards long.
const int adsPerList = 8;

/// Whether an ad follows the card at [index] of [count]. Never after the
/// last card: an ad sits between content.
bool adFollowsCard(int index, int count) =>
    (index + 1) % cardsBetweenAds == 0 &&
    index + 1 < count &&
    index + 1 <= cardsBetweenAds * adsPerList;

/// The paragraph an article's ad follows, or null for an article too short
/// to carry one besides the ad under its text.
int? adParagraph(List<String> paragraphs) {
  final length = paragraphs.fold(0, (sum, text) => sum + text.length);
  if (paragraphs.length < 3 || length < 900) return null;
  return paragraphs.length ~/ 2;
}

/// How often the full-screen ad may appear: at most once in [pages] IPO
/// pages, and never within [gap] of the last one.
final class LeavePacing {
  static const int pages = 3;
  static const Duration gap = Duration(minutes: 3);

  int _left = 0;
  DateTime? _shownAt;

  void left() => _left++;

  void shown(DateTime now) {
    _left = 0;
    _shownAt = now;
  }

  bool due(DateTime now) => _left >= pages && _rested(now);

  /// Whether going back from the page now open could show one. The gap is
  /// not asked about: it may pass while the page is being read.
  bool get nextMayShow => _left + 1 >= pages;

  bool _rested(DateTime now) {
    final shownAt = _shownAt;
    return shownAt == null || now.difference(shownAt) >= gap;
  }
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

  /// The unit to request for [placement], or null for no ad there. A
  /// [tester] sees an ad wherever a reader would, but always Google's test
  /// one.
  String? unitFor(
    AdPlacement placement, {
    required bool allowedByServer,
    bool tester = false,
  }) {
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
    return tester ? placement.format.testUnit : unit;
  }
}
