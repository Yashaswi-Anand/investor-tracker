import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Sends the app's uncaught errors to the admin error log: the Firestore
/// `error_logs` collection, read on the website at /configuration?tab=errors.
///
/// The website's copy of these rules is web/lib/error-log.js, which explains
/// the collection. In short: one document per kind of error (its id a hash
/// of the message and screen with numbers blanked out), so the same crash on
/// a thousand phones is one entry whose `count` goes up. PANs, email
/// addresses, long numbers and tokens are masked before anything is sent.
///
/// Debug builds only print. Nothing here ever throws: reporting an error must
/// not become the error.
class ErrorReporter {
  ErrorReporter._();

  static const _collection = 'error_logs';
  static const _perLaunch = 10;
  static const _maxMessage = 500;
  static const _maxWhere = 300;
  static const _maxDetail = 4000;
  static const _maxVersion = 60;

  static bool _enabled = false;
  static String _version = '';
  static int _sent = 0;
  static final Set<String> _sentIds = <String>{};

  /// The screen the user is on, kept up to date by the router (optional).
  static String currentScreen = '';

  /// Hooks Flutter's and the platform's error handlers. Call once, after
  /// Firebase has started; without Firebase nothing is sent.
  static void install({required bool firebaseReady, required String version}) {
    _enabled = firebaseReady && !kDebugMode;
    _version = version;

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
      report(error, stack, context: 'Uncaught (platform)');
      return previousPlatform?.call(error, stack) ?? true;
    };
  }

  /// Report one error. Safe to call from a catch block, too.
  static void report(
    Object error,
    StackTrace? stack, {
    String context = '',
    bool warning = false,
  }) {
    if (!_enabled) {
      debugPrint('error (not reported): $error');
      return;
    }
    unawaited(_send(error, stack, context, warning));
  }

  static Future<void> _send(
    Object error,
    StackTrace? stack,
    String context,
    bool warning,
  ) async {
    try {
      final message = _clip(_messageOf(error), _maxMessage);
      final where = _clip(currentScreen, _maxWhere);
      final id = logId(
        'app',
        message.isEmpty ? 'Unknown error' : message,
        where,
      );
      if (_sentIds.contains(id) || _sent >= _perLaunch) return;
      _sentIds.add(id);
      _sent += 1;

      final platform = defaultTargetPlatform.name;
      final detail = _clip(
        [
          if (context.isNotEmpty) context,
          if (stack != null) stack.toString(),
          'Platform: $platform',
        ].join('\n\n'),
        _maxDetail,
      );

      await FirebaseFirestore.instance.collection(_collection).doc(id).set({
        'source': 'app',
        'level': warning ? 'warning' : 'error',
        'message': message.isEmpty ? 'Unknown error' : message,
        'where': where,
        'detail': detail,
        'version': _clip(_version, _maxVersion),
        'resolved': false,
        'count': FieldValue.increment(1),
        'lastAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on Object catch (e) {
      debugPrint('error-log: could not send ($e)');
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

  /// Same failure, same id; numbers do not make it a different failure.
  /// Matches the shape web/lib/error-log.js gives its ids.
  @visibleForTesting
  static String logId(String source, String message, String where) {
    final shape = '$source|$message|$where'
        .toLowerCase()
        .replaceAll(RegExp(r'[0-9a-f]{8,}'), '#')
        .replaceAll(RegExp(r'\d+'), '#');
    var a = 0x811c9dc5;
    var b = 0x01000193 ^ 0x5bd1e995;
    for (final c in shape.codeUnits) {
      a = ((a ^ c) * 0x01000193) & 0xffffffff;
      b = ((b ^ c) * (0x01000193 + 2)) & 0xffffffff;
    }
    String hex(int v) => v.toRadixString(16).padLeft(8, '0');
    return '$source-${hex(a)}${hex(b)}';
  }
}
