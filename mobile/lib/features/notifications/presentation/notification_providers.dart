import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/result/result.dart';
import '../../settings/presentation/settings_providers.dart';
import '../data/alert_history_data_source.dart';
import '../data/notification_repository_impl.dart';
import '../domain/notification_settings.dart';
import '../domain/sent_alert.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepositoryImpl(
    prefs: ref.watch(sharedPreferencesProvider),
    available: ref.watch(firebaseReadyProvider),
    // Alerts are written in English and Hindi only; the repository maps
    // every other language to English.
    locale: () =>
        ref.read(languageChoiceProvider) ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode,
  ),
);

/// The settings screen's state.
final class NotificationState {
  const NotificationState({
    required this.settings,
    required this.permission,
    this.busy = false,
    this.lastFailure,
  });

  final NotificationSettings settings;
  final PushPermission permission;
  final bool busy;
  final Failure? lastFailure;

  /// The master switch shows on only when alerts can actually arrive.
  bool get active => settings.enabled && permission == PushPermission.granted;

  NotificationState copyWith({
    NotificationSettings? settings,
    PushPermission? permission,
    bool? busy,
    Failure? Function()? lastFailure,
  }) => NotificationState(
    settings: settings ?? this.settings,
    permission: permission ?? this.permission,
    busy: busy ?? this.busy,
    lastFailure: lastFailure == null ? this.lastFailure : lastFailure(),
  );
}

final notificationControllerProvider =
    AsyncNotifierProvider<NotificationController, NotificationState>(
      NotificationController.new,
      retry: noAutoRetry,
    );

final class NotificationController extends AsyncNotifier<NotificationState> {
  NotificationRepository get _repo => ref.read(notificationRepositoryProvider);

  @override
  Future<NotificationState> build() async {
    final repo = ref.watch(notificationRepositoryProvider);
    return NotificationState(
      settings: repo.loadLocal(),
      permission: await repo.permission(),
    );
  }

  /// The master switch. Turning it on asks the system for permission —
  /// this must only run from a tap.
  Future<PushPermission> setEnabled(bool on) async {
    final current = state.value;
    if (current == null) return PushPermission.unavailable;
    if (!on) {
      await _apply(current.settings.copyWith(enabled: false));
      return current.permission;
    }
    state = AsyncData(current.copyWith(busy: true));
    var permission = current.permission;
    if (permission != PushPermission.granted) {
      permission = await _repo.requestPermission();
    }
    if (!ref.mounted) return permission;
    if (permission != PushPermission.granted) {
      state = AsyncData(current.copyWith(permission: permission, busy: false));
      return permission;
    }
    state = AsyncData(current.copyWith(permission: permission));
    await _apply(current.settings.copyWith(enabled: true));
    return permission;
  }

  Future<void> setType(NotificationType type, bool on) async {
    final current = state.value;
    if (current == null) return;
    await _apply(current.settings.copyWith(type: type, value: on));
  }

  /// Re-reads the permission, e.g. after the reader returns from system
  /// settings.
  Future<void> recheck() async {
    final current = state.value;
    if (current == null) return;
    final permission = await _repo.permission();
    if (ref.mounted) {
      state = AsyncData(current.copyWith(permission: permission));
    }
  }

  /// Removes this phone's registration and saved choices, then starts over
  /// from the defaults (alerts off).
  Future<Result<void>> deleteDeviceData() async {
    final result = await _repo.deleteDeviceData();
    if (result.isOk && ref.mounted) ref.invalidateSelf();
    return result;
  }

  Future<void> _apply(NotificationSettings next) async {
    final before = state.value!;
    // Optimistic: the switch moves at once, and moves back on failure.
    state = AsyncData(
      before.copyWith(settings: next, busy: true, lastFailure: () => null),
    );
    final result = await _repo.save(next);
    if (!ref.mounted) return;
    state = AsyncData(switch (result) {
      Ok() => state.value!.copyWith(busy: false),
      Err(:final failure) => before.copyWith(
        busy: false,
        lastFailure: () => failure,
      ),
    });
  }
}

/// The last [SentAlert.historySize] alerts, for the settings screen.
/// Pull-to-refresh or reopening the screen fetches again.
final alertHistoryProvider = FutureProvider.autoDispose<List<SentAlert>>(
  (ref) => AlertHistoryDataSource(ref.watch(supabaseDioProvider)).fetchRecent(),
  retry: noAutoRetry,
);
