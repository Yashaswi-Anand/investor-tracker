import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Starts Google's ad SDK, once, and only when a slot is about to be shown.
/// A build with ads off never calls into it.
abstract final class AdService {
  static Future<bool>? _ready;

  /// Whether an ad may be requested now. A failed start is tried again by
  /// the next slot.
  static Future<bool> ready({required bool sample}) async {
    final starting = _ready ??= _start(sample: sample);
    final ok = await starting;
    if (!ok) _ready = null;
    return ok;
  }

  static Future<bool> _start({required bool sample}) async {
    try {
      // Google's sample app id has no consent message of its own.
      if (!sample && !await _consent()) return false;
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
      );
      await MobileAds.instance.initialize();
      return true;
    } on Object catch (error) {
      debugPrint('Ads did not start: $error');
      return false;
    }
  }

  /// Google's consent form where the law requires one (EEA, UK,
  /// Switzerland); elsewhere it answers at once without asking.
  static Future<bool> _consent() async {
    final updated = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      updated.complete,
      (error) {
        debugPrint('Ad consent: ${error.message}');
        updated.complete();
      },
    );
    await updated.future;
    await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
    return ConsentInformation.instance.canRequestAds();
  }

  /// Whether this reader must be offered a way to change their answer.
  static Future<bool> choicesRequired() async {
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } on Object {
      return false;
    }
  }

  static Future<void> showChoices() =>
      ConsentForm.showPrivacyOptionsForm((_) {});
}
