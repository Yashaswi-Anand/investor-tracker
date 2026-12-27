import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Sends the app's uncaught errors to Firebase Crashlytics (Firebase console,
/// Release & Monitor, Crashlytics), which also catches native crashes that
/// Dart never sees. Up to version 1.4.0 they went to the website's error log.
///
/// The message is passed through [scrub] first: PANs, email addresses, long
/// numbers and tokens are masked. No user id is ever set.
///
/// Debug builds only print. Nothing here ever throws: reporting an error must
/// not become the error.
class ErrorReporter {
  ErrorReporter._();

  static const _perLaunch = 10;
  static const _maxMessage = 500;

  static bool _enabled = false;
  static final Set<String> _sent = <String>{};

  /// The path the user is on, kept up to date by the router.
  static String currentScreen = '';

  /// Hooks Flutter's and the platform's error handlers. Call once, after
  /// Firebase has started; without Firebase nothing is sent.
  static Future<void> install({
    required bool firebaseReady,
    required String flavor,
  }) async {
    _enabled = firebaseReady && !kDebugMode;

    final previousFlutter = FlutterError.onError;
    FlutterError.onError = (details) {
      previousFlutter?.call(details);
      report(
        details.exception,
        details.stack,
        context: details.context?.toDescription() ?? details.library ?? '',
      );
    };

    final previousPlatform = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack, context: 'Uncaught (platform)', fatal: true);
      return previousPlatform?.call(error, stack) ?? true;
    };

    if (!firebaseReady) return;
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCrashlyticsCollectionEnabled(_enabled);
      await crashlytics.setCustomKey('flavor', flavor);
    } on Object catch (e) {
      debugPrint('crashlytics: could not start ($e)');
    }
  }

  /// Report one error. Safe to call from a catch block, too.
  static void report(
    Object error,
    StackTrace? stack, {
    String context = '',
    bool fatal = false,
  }) {
    if (!_enabled) {
      debugPrint('error (not reported): $error');
      return;
    }
    unawaited(_send(error, stack, context, fatal));
  }

  static Future<void> _send(
    Object error,
    StackTrace? stack,
    String context,
    bool fatal,
  ) async {
    try {
      final message = _clip(_messageOf(error), _maxMessage);
      // The same failure on the same screen once per launch, and a widget
      // that throws on every frame cannot flood the report.
      final repeat = !_sent.add('$currentScreen|$message');
      if (!fatal && (repeat || _sent.length > _perLaunch)) return;
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCustomKey('screen', scrub(currentScreen));
      await crashlytics.recordError(
        message.isEmpty ? 'Unknown error' : message,
        stack,
        reason: context.isEmpty ? null : scrub(context),
        fatal: fatal,
        printDetails: false,
      );
    } on Object catch (e) {
      debugPrint('crashlytics: could not send ($e)');
    }
  }

  static String _messageOf(Object error) {
    final type = error.runtimeType.toString();
    final text = error.toString();
    return text.startsWith(type) ? text : '$type: $text';
  }

  /// Replace anything that could identify a person.
  @visibleForTesting
  static String scrub(String text) {
    return text
        .replaceAll(RegExp(r'eyJ[\w-]{8,}\.[\w-]{8,}\.[\w-]{8,}'), '[token]')
        .replaceAll(
          RegExp(r'Bearer\s+[\w.~+/=-]+', caseSensitive: false),
          'Bearer [hidden]',
        )
        .replaceAllMapped(
          RegExp(
            r'''\b(key|token|apikey|api_key|access_token|secret|password|pan)=([^&\s"'<>]+)''',
            caseSensitive: false,
          ),
          (m) => '${m[1]}=[hidden]',
        )
        .replaceAll(RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'), '[email]')
        .replaceAll(
          // Not \b: "_" is a word character, so \b never fires inside
          // "some-slug_ABCDE1234F" (the allotment document id).
          RegExp(
            r'(?<![A-Za-z0-9])[A-Z]{5}[0-9]{4}[A-Z](?![A-Za-z0-9])',
            caseSensitive: false,
          ),
          '[PAN]',
        )
        .replaceAll(RegExp(r'\busers/[A-Za-z0-9_-]{6,}'), 'users/[uid]')
        .replaceAll(
          RegExp(r'(?<!\d)(?:\+?91[\s-]?)?[6-9]\d{4}[\s-]?\d{5}(?!\d)'),
          '[phone]',
        )
        .replaceAll(RegExp(r'\b\d{10,}\b'), '[number]');
  }

  static String _clip(String text, int max) {
    final value = scrub(text).trim();
    return value.length > max ? '${value.substring(0, max - 1)}…' : value;
  }
}
