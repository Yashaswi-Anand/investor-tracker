import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/providers/core_providers.dart';
import 'ad_rules.dart';
import 'ad_service.dart';
import 'ad_slot.dart';

/// A loaded full-screen ad.
abstract interface class FullScreenAd {
  void show();
  void dispose();
}

/// Fetches one, or null when there is none to show. Overridden in tests.
typedef FullScreenAdLoader =
    Future<FullScreenAd?> Function(String unit, {required bool sample});

final fullScreenAdLoaderProvider = Provider<FullScreenAdLoader>(
  (ref) => _loadInterstitial,
);

Future<FullScreenAd?> _loadInterstitial(
  String unit, {
  required bool sample,
}) async {
  if (!await AdService.ready(sample: sample)) return null;
  final loaded = Completer<FullScreenAd?>();
  await InterstitialAd.load(
    adUnitId: unit,
    // Never based on what a reader did elsewhere.
    request: const AdRequest(nonPersonalizedAds: true),
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: (ad) => loaded.complete(_Interstitial(ad)),
      onAdFailedToLoad: (error) {
        debugPrint(
          'Full-screen ad did not load: ${error.code} '
          '${error.message}',
        );
        loaded.complete(null);
      },
    ),
  );
  return loaded.future;
}

final class _Interstitial implements FullScreenAd {
  _Interstitial(this._ad);

  final InterstitialAd _ad;

  @override
  void show() {
    _ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) => unawaited(ad.dispose()),
      onAdFailedToShowFullScreenContent: (ad, _) => unawaited(ad.dispose()),
    );
    unawaited(_ad.show());
  }

  @override
  void dispose() => unawaited(_ad.dispose());
}

final leaveAdProvider = Provider<LeaveAdController>((ref) {
  final controller = LeaveAdController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});

/// The full-screen ad between an IPO's page and the list behind it.
///
/// It is shown on the way out, never on the way in: Google Play names an ad
/// between a tap and what the tap asked for as a violation. It is fetched
/// ahead, so it is either ready the moment the reader goes back or not shown
/// at all; nobody waits for it.
final class LeaveAdController {
  LeaveAdController(this._ref);

  final Ref _ref;
  final LeavePacing _pacing = LeavePacing();

  FullScreenAd? _ad;
  String? _adUnit;
  DateTime? _adAt;
  bool _loading = false;

  DateTime _now() => _ref.read(clockProvider)();

  String? get _unit => _ref.read(adUnitProvider(AdPlacement.ipoLeave));

  /// An IPO's page opened: fetch the ad if leaving it may show one.
  Future<void> opened() async {
    final unit = _unit;
    if (unit == null || _loading || !_pacing.nextMayShow) return;
    if (_usable(unit)) return;
    _drop();
    _loading = true;
    try {
      final ad = await _ref.read(fullScreenAdLoaderProvider)(
        unit,
        sample: _ref.read(adSettingsProvider).isSample,
      );
      _ad = ad;
      _adUnit = unit;
      _adAt = _now();
    } on Object catch (error) {
      debugPrint('Full-screen ad did not load: $error');
    } finally {
      _loading = false;
    }
  }

  /// The reader went back from an IPO's page.
  void left() {
    _pacing.left();
    final unit = _unit;
    if (unit == null || !_pacing.due(_now()) || !_usable(unit)) return;
    final ad = _ad!;
    _ad = null;
    _pacing.shown(_now());
    ad.show();
  }

  /// Ready, from the unit in force now (a tester may just have switched),
  /// and inside the hour Google keeps an ad valid.
  bool _usable(String unit) =>
      _ad != null &&
      _adUnit == unit &&
      _now().difference(_adAt!) < const Duration(minutes: 55);

  void _drop() {
    _ad?.dispose();
    _ad = null;
  }

  void dispose() => _drop();
}

/// Wraps an IPO's page, to notice it opening and the reader going back.
/// Being replaced by another screen (an alert tapped, a tab chosen) is not
/// going back, and shows nothing.
class LeaveAd extends ConsumerStatefulWidget {
  const LeaveAd({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LeaveAd> createState() => _LeaveAdState();
}

class _LeaveAdState extends ConsumerState<LeaveAd> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(leaveAdProvider).opened());
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) ref.read(leaveAdProvider).left();
    },
    child: widget.child,
  );
}
