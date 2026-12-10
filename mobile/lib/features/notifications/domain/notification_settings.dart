import '../../../core/result/result.dart';

/// The six IPO alerts. The ids are shared with the website and the
/// scheduler (scraper/notify_rules.py) — they are the Firestore keys.
enum NotificationType {
  newIpo('new_ipo'),
  ipoOpen('ipo_open'),
  ipoClosing('ipo_closing'),
  allotment('allotment'),
  listing('listing'),
  listingResult('listing_result');

  const NotificationType(this.id);

  final String id;
}

/// The master switch and one switch per type.
///
/// Turning the master off keeps [prefs] as they are, so turning it back on
/// restores exactly what was chosen.
final class NotificationSettings {
  const NotificationSettings({required this.enabled, required this.prefs});

  /// Off until the reader turns it on; every type on.
  static final NotificationSettings initial = NotificationSettings(
    enabled: false,
    prefs: {for (final type in NotificationType.values) type: true},
  );

  final bool enabled;
  final Map<NotificationType, bool> prefs;

  bool wants(NotificationType type) => enabled && (prefs[type] ?? true);

  NotificationSettings copyWith({
    bool? enabled,
    NotificationType? type,
    bool? value,
  }) => NotificationSettings(
    enabled: enabled ?? this.enabled,
    prefs: type == null ? prefs : {...prefs, type: value ?? true},
  );

  /// The Firestore / JSON shape: {enabled, prefs: {new_ipo: true, ...}}.
  Map<String, Object> toJson() => {
    'enabled': enabled,
    'prefs': {
      for (final type in NotificationType.values) type.id: prefs[type] ?? true,
    },
  };

  /// Tolerant: unknown keys ignored, missing or non-bool ones on.
  static NotificationSettings fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return initial;
    final raw = json['prefs'];
    final prefs = raw is Map<String, dynamic> ? raw : const <String, dynamic>{};
    return NotificationSettings(
      enabled: json['enabled'] == true,
      prefs: {
        for (final type in NotificationType.values)
          type: prefs[type.id] is bool ? prefs[type.id] as bool : true,
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationSettings &&
      other.enabled == enabled &&
      NotificationType.values.every((t) => other.prefs[t] == prefs[t]);

  @override
  int get hashCode => Object.hash(
    enabled,
    Object.hashAll(NotificationType.values.map((t) => prefs[t])),
  );
}

/// What the operating system allows.
enum PushPermission { granted, denied, notDetermined, unavailable }

/// Device-side notification state and registration.
abstract interface class NotificationRepository {
  /// False when this build has no Firebase values, so push cannot work.
  bool get available;

  /// This install's random id: what the scheduler logs deliveries against
  /// and what `python notify.py --test-device` takes.
  String get deviceId;

  NotificationSettings loadLocal();

  Future<PushPermission> permission();

  /// Shows the system prompt. Call only from a tap.
  Future<PushPermission> requestPermission();

  /// Saves the settings on the device and, when permitted, writes this
  /// install's push registration so the scheduler applies them.
  Future<Result<void>> save(NotificationSettings settings);

  /// Rewrites the registration if the token changed. Safe to call often.
  Future<void> refreshRegistration();

  /// Deletes everything this install holds about the reader: its push
  /// registration on the server, the push token, and the choices saved on
  /// the phone. On failure nothing local is cleared, so it can be retried.
  Future<Result<void>> deleteDeviceData();
}
