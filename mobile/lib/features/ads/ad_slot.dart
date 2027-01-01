import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../config/env.dart';
import '../../core/constants/storage_keys.dart';
import '../../core/providers/core_providers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../app_config/presentation/providers/app_config_providers.dart';
import 'ad_rules.dart';
import 'ad_service.dart';

/// This build's ad ids; overridden in tests.
final adSettingsProvider = Provider<AdSettings>(
  (ref) => AdSettings(
    enabled: Env.adsEnabled,
    isProduction: Env.isProduction,
    appId: Env.admobAppId,
    units: const {
      AdPlacement.homeTop: Env.admobUnitHomeTop,
      AdPlacement.homeList: Env.admobUnitHomeList,
      AdPlacement.newsList: Env.admobUnitNewsList,
      AdPlacement.ipoCards: Env.admobUnitIpoCards,
      AdPlacement.articleMiddle: Env.admobUnitArticleMiddle,
      AdPlacement.settings: Env.admobUnitSettings,
      AdPlacement.settingsTop: Env.admobUnitSettingsTop,
      AdPlacement.alertsTop: Env.admobUnitAlertsTop,
      AdPlacement.alertsList: Env.admobUnitAlertsList,
      AdPlacement.ipoFinancials: Env.admobUnitFinancials,
      AdPlacement.ipoEnd: Env.admobUnitDetailEnd,
      AdPlacement.ipoLeave: Env.admobUnitLeave,
      AdPlacement.ipoList: Env.admobUnitList,
      AdPlacement.ipoDetail: Env.admobUnitDetail,
      AdPlacement.article: Env.admobUnitArticle,
    },
  ),
);

/// Whether this phone belongs to a tester. The app has no sign-in, so a
/// tester is known by the phone, not by an email. Two ways to be one:
///
///   * tapping the version in Settings seven times (again to undo)
///   * running a production build that did not come from Google Play, which
///     only the team does
final adTesterProvider = NotifierProvider<AdTesterNotifier, bool>(
  AdTesterNotifier.new,
);

final class AdTesterNotifier extends Notifier<bool> {
  static const String _play = 'com.android.vending';

  /// A copied build stays a tester's whatever the switch says.
  bool get _copied =>
      ref.read(adSettingsProvider).isProduction &&
      ref.read(packageInfoProvider).installerStore != _play;

  @override
  bool build() =>
      _copied ||
      (ref.read(sharedPreferencesProvider).getBool(StorageKeys.adTester) ??
          false);

  Future<void> toggle() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final on = !(prefs.getBool(StorageKeys.adTester) ?? false);
    state = _copied || on;
    await prefs.setBool(StorageKeys.adTester, on);
  }
}

/// The unit for a placement, or null for no ad. The server's switch is off
/// unless the config says otherwise.
final adUnitProvider = Provider.family<String?, AdPlacement>(
  (ref, placement) => ref
      .watch(adSettingsProvider)
      .unitFor(
        placement,
        allowedByServer: ref.watch(
          configOrFallbackProvider.select((c) => c.flag('show_ads')),
        ),
        tester: ref.watch(adTesterProvider),
      ),
);

/// Whether Settings must offer Google's consent form again.
final adChoicesRequiredProvider = FutureProvider<bool>((ref) async {
  final on = AdPlacement.values.any(
    (p) => ref.watch(adUnitProvider(p)) != null,
  );
  return on && await AdService.choicesRequired();
});

/// One labelled ad, or nothing at all: no box, no gap, no request, while
/// any rule in ad_rules.dart says no.
class AdSlot extends ConsumerWidget {
  const AdSlot({
    required this.placement,
    this.clearance = 0,
    this.margin = EdgeInsets.zero,
    super.key,
  });

  final AdPlacement placement;

  /// Free space under the ad, for a screen with a bar floating over its end:
  /// a thumb reaching for the bar must not land on an ad.
  final double clearance;

  /// The gap to the content around a video ad. It goes when the ad does.
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(adUnitProvider(placement));
    if (unit == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: clearance),
      child: _Ad(
        // A video ad is drawn once, in the theme of that moment, so a reader
        // who switches between light and dark gets a new one.
        key: ValueKey((
          unit,
          placement.format.isVideo ? Theme.of(context).brightness : null,
        )),
        unit: unit,
        format: placement.format,
        margin: margin,
        sample: ref.watch(adSettingsProvider).isSample,
      ),
    );
  }
}

class _Ad extends StatefulWidget {
  const _Ad({
    required this.unit,
    required this.format,
    required this.margin,
    required this.sample,
    super.key,
  }) : assert(format != AdFormat.fullScreen, 'leave_ad.dart shows those');

  final String unit;
  final AdFormat format;
  final EdgeInsets margin;
  final bool sample;

  @override
  State<_Ad> createState() => _AdState();
}

class _AdState extends State<_Ad> with AutomaticKeepAliveClientMixin {
  /// Kept free from the start, so an arriving ad moves nothing under a thumb.
  static const double _bannerHeight = 100;

  /// The heights of video_ad_compact.xml and video_ad_wide.xml
  /// (android/…/res/layout). Both leave the video 120, Google's least.
  static const double _videoHeight = 144;
  static const double _wideHeight = 184;

  AdWithView? _ad;
  bool _asked = false;
  bool _loaded = false;
  bool _failed = false;

  /// One request per slot, however often a list scrolls past it.
  @override
  bool get wantKeepAlive => !_failed;

  @override
  void dispose() {
    unawaited(_ad?.dispose());
    super.dispose();
  }

  Future<void> _load(int width) async {
    if (!await AdService.ready(sample: widget.sample)) {
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (widget.format.isVideo) {
      // Let a change of theme finish, or the ad keeps a colour half way.
      await Future<void>.delayed(kThemeAnimationDuration);
    }
    if (!mounted) return;
    // Never based on what a reader did elsewhere.
    const request = AdRequest(nonPersonalizedAds: true);
    final AdWithView ad = widget.format == AdFormat.banner
        ? BannerAd(
            adUnitId: widget.unit,
            size: AdSize.getInlineAdaptiveBannerAdSize(
              width,
              _bannerHeight.toInt(),
            ),
            request: request,
            listener: BannerAdListener(
              onAdLoaded: _onLoaded,
              onAdFailedToLoad: _onFailed,
            ),
          )
        : NativeAd(
            adUnitId: widget.unit,
            factoryId: widget.format == AdFormat.wideVideo
                ? 'wideVideo'
                : 'compactVideo',
            customOptions: _colors(Theme.of(context).colorScheme),
            request: request,
            nativeAdOptions: NativeAdOptions(
              mediaAspectRatio: MediaAspectRatio.landscape,
              videoOptions: VideoOptions(startMuted: true),
            ),
            listener: NativeAdListener(
              onAdLoaded: _onLoaded,
              onAdFailedToLoad: _onFailed,
            ),
          );
    _ad = ad;
    await ad.load();
  }

  void _onLoaded(Ad _) {
    if (mounted) setState(() => _loaded = true);
  }

  void _onFailed(Ad ad, LoadAdError error) {
    debugPrint('Ad did not load: ${error.code} ${error.message}');
    unawaited(ad.dispose());
    _ad = null;
    if (mounted) setState(() => _failed = true);
  }

  /// Read by VideoAd.kt.
  static Map<String, Object> _colors(ColorScheme scheme) => {
    'background': scheme.surfaceContainerHigh.toARGB32(),
    'outline': scheme.outlineVariant.toARGB32(),
    'text': scheme.onSurface.toARGB32(),
    'muted': scheme.onSurfaceVariant.toARGB32(),
    'accent': scheme.primary.toARGB32(),
    'onAccent': scheme.onPrimary.toARGB32(),
  };

  /// The ad's space, empty until it arrives.
  Widget _space(double height) => LayoutBuilder(
    builder: (context, box) {
      if (!_asked) {
        _asked = true;
        unawaited(_load(box.maxWidth.truncate()));
      }
      final ad = _ad;
      return SizedBox(
        height: height,
        width: double.infinity,
        child: _loaded && ad != null ? AdWidget(ad: ad) : null,
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_failed) return const SizedBox.shrink();
    // The video ad draws its own card and its own "Ad" badge.
    if (widget.format.isVideo) {
      return Padding(
        padding: widget.margin,
        child: _space(
          widget.format == AdFormat.wideVideo ? _wideHeight : _videoHeight,
        ),
      );
    }
    final theme = Theme.of(context);
    final line = theme.colorScheme.outlineVariant.withValues(alpha: 0.7);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: line),
            bottom: BorderSide(color: line),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Text(
                AppLocalizations.of(context).adLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              _space(_bannerHeight),
            ],
          ),
        ),
      ),
    );
  }
}
