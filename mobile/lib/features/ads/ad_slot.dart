import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../config/env.dart';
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
      AdPlacement.ipoList: Env.admobUnitList,
      AdPlacement.ipoDetail: Env.admobUnitDetail,
      AdPlacement.article: Env.admobUnitArticle,
    },
  ),
);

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
      ),
);

/// Whether Settings must offer Google's consent form again.
final adChoicesRequiredProvider = FutureProvider<bool>((ref) async {
  final on = AdPlacement.values.any(
    (p) => ref.watch(adUnitProvider(p)) != null,
  );
  return on && await AdService.choicesRequired();
});

/// One labelled banner, or nothing at all: no box, no gap, no request, while
/// any rule in ad_rules.dart says no.
class AdSlot extends ConsumerWidget {
  const AdSlot({required this.placement, this.clearance = 0, super.key});

  final AdPlacement placement;

  /// Free space under the ad, for a screen with a bar floating over its end:
  /// a thumb reaching for the bar must not land on an ad.
  final double clearance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(adUnitProvider(placement));
    if (unit == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: clearance),
      child: _Banner(
        key: ValueKey(unit),
        unit: unit,
        sample: ref.watch(adSettingsProvider).isSample,
      ),
    );
  }
}

class _Banner extends StatefulWidget {
  const _Banner({required this.unit, required this.sample, super.key});

  final String unit;
  final bool sample;

  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> with AutomaticKeepAliveClientMixin {
  /// Kept free from the start, so an arriving ad moves nothing under a thumb.
  static const double _height = 100;

  BannerAd? _ad;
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
    if (!mounted) return;
    final ad = BannerAd(
      adUnitId: widget.unit,
      size: AdSize.getInlineAdaptiveBannerAdSize(width, _height.toInt()),
      // Never based on what a reader did elsewhere.
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Ad did not load: ${error.code} ${error.message}');
          unawaited(ad.dispose());
          _ad = null;
          if (mounted) setState(() => _failed = true);
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_failed) return const SizedBox.shrink();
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
              LayoutBuilder(
                builder: (context, box) {
                  if (!_asked) {
                    _asked = true;
                    unawaited(_load(box.maxWidth.truncate()));
                  }
                  final ad = _ad;
                  return SizedBox(
                    height: _height,
                    width: double.infinity,
                    child: _loaded && ad != null ? AdWidget(ad: ad) : null,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
