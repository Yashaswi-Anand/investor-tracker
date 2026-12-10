import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart'
    hide NotificationSettings;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/storage_keys.dart';
import '../../../core/errors/failure.dart';
import '../../../core/result/result.dart';
import '../domain/notification_settings.dart';

/// Notification settings on the device, and this install's registration in
/// Firestore (`push_devices/{deviceId}`) — the same document shape the
/// website writes, so the scheduler treats both alike. Rules:
/// firebase/firestore.rules.
///
/// Firebase is optional in this app (see config/firebase_setup.dart). Built
/// without it, [available] is false: settings still save on the device and
/// the screen says alerts are not set up in this build.
final class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl({
    required this._prefs,
    required this.available,
    required this._locale,
    this._messaging,
    this._firestore,
  });

  final SharedPreferences _prefs;
  @override
  final bool available;
  final String Function() _locale;
  final FirebaseMessaging? _messaging;
  final FirebaseFirestore? _firestore;

  FirebaseMessaging get _fcm => _messaging ?? FirebaseMessaging.instance;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  String get _platform =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  /// 16 random bytes, base64url — the same form as the website's ids.
  @override
  String get deviceId {
    final existing = _prefs.getString(StorageKeys.notificationDeviceId);
    if (existing != null &&
        RegExp(r'^[A-Za-z0-9_-]{22,64}$').hasMatch(existing)) {
      return existing;
    }
    final random = Random.secure();
    final id = base64Url
        .encode(List<int>.generate(16, (_) => random.nextInt(256)))
        .replaceAll('=', '');
    _prefs.setString(StorageKeys.notificationDeviceId, id);
    return id;
  }

  @override
  NotificationSettings loadLocal() {
    final raw = _prefs.getString(StorageKeys.notificationSettings);
    if (raw == null) return NotificationSettings.initial;
    try {
      return NotificationSettings.fromJson(jsonDecode(raw));
    } on FormatException {
      return NotificationSettings.initial;
    }
  }

  @override
  Future<PushPermission> permission() async {
    if (!available) return PushPermission.unavailable;
    return _map((await _fcm.getNotificationSettings()).authorizationStatus);
  }

  @override
  Future<PushPermission> requestPermission() async {
    if (!available) return PushPermission.unavailable;
    final result = await _fcm.requestPermission();
    return _map(result.authorizationStatus);
  }

  static PushPermission _map(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => PushPermission.granted,
    AuthorizationStatus.denied ||
    AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.notDetermined => PushPermission.notDetermined,
  };

  @override
  Future<Result<void>> save(NotificationSettings settings) async {
    await _prefs.setString(
      StorageKeys.notificationSettings,
      jsonEncode(settings.toJson()),
    );
    if (!available || await permission() != PushPermission.granted) {
      return const Ok(null);
    }
    return guard(() => _register(settings));
  }

  @override
  Future<void> refreshRegistration() async {
    if (!available) return;
    final settings = loadLocal();
    if (!settings.enabled || await permission() != PushPermission.granted) {
      return;
    }
    try {
      await _register(settings, onlyIfChanged: true);
    } on Object catch (error) {
      debugPrint('Push registration refresh failed: $error');
    }
  }

  @override
  Future<Result<void>> deleteDeviceData() => guard(() async {
    // Only an id that was ever written can have a server document; reading
    // [deviceId] here would mint a fresh one just to delete nothing.
    final id = _prefs.getString(StorageKeys.notificationDeviceId);
    if (available) {
      if (id != null) await _db.collection('push_devices').doc(id).delete();
      // The counterpart of getToken() in _register(): registration tokens,
      // deliberately, until server and clients move to FCM's newer path.
      // ignore: deprecated_member_use
      await _fcm.deleteToken();
    }
    for (final key in const [
      StorageKeys.notificationDeviceId,
      StorageKeys.notificationSettings,
      StorageKeys.notificationSyncFingerprint,
      StorageKeys.notificationSyncAt,
    ]) {
      await _prefs.remove(key);
    }
  });

  Future<void> _register(
    NotificationSettings settings, {
    bool onlyIfChanged = false,
  }) async {
    // A registration token, deliberately: the scheduler sends through FCM
    // HTTP v1 to registration tokens, the same as the website's. register()
    // / onRegistered hand out an installation id for FCM's newer direct-send
    // path instead; moving to it is a change to server and clients at once.
    // ignore: deprecated_member_use
    final token = await _fcm.getToken();
    if (token == null || token.isEmpty) {
      throw const UnexpectedFailure('No push token');
    }
    final fingerprint = jsonEncode([token, settings.toJson(), _locale()]);
    final last = _prefs.getString(StorageKeys.notificationSyncFingerprint);
    final lastAt = _prefs.getInt(StorageKeys.notificationSyncAt) ?? 0;
    final weekOld =
        DateTime.now().millisecondsSinceEpoch - lastAt >
        const Duration(days: 7).inMilliseconds;
    if (onlyIfChanged && last == fingerprint && !weekOld) return;

    // The whole document, every time: the rules allow no reads, and a full
    // write needs none. No uid yet — the app has no sign-in until Part 3.
    await _db.collection('push_devices').doc(deviceId).set({
      'token': token,
      'platform': _platform,
      ...settings.toJson(),
      'uid': null,
      'locale': _locale() == 'hi' ? 'hi' : 'en',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _prefs.setString(
      StorageKeys.notificationSyncFingerprint,
      fingerprint,
    );
    await _prefs.setInt(
      StorageKeys.notificationSyncAt,
      DateTime.now().millisecondsSinceEpoch,
    );
  }
}
