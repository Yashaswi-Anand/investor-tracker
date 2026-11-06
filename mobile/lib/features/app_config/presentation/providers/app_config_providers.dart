import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/env.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/app_version.dart';
import '../../data/datasources/bundled_config_data_source.dart';
import '../../data/datasources/config_local_data_source.dart';
import '../../data/datasources/config_remote_data_source.dart';
import '../../data/datasources/firebase_config_data_source.dart';
import '../../data/datasources/rest_config_data_source.dart';
import '../../data/repositories/app_config_repository_impl.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/entities/app_status.dart';
import '../../domain/repositories/app_config_repository.dart';
import '../../domain/usecases/check_app_status.dart';
import '../../domain/usecases/get_active_announcement.dart';
import '../../domain/usecases/get_active_banners.dart';
import '../../domain/usecases/get_home_sections.dart';
import '../../domain/usecases/resolve_active_theme.dart';

// ---------------------------------------------------------------------------
// Wiring
// ---------------------------------------------------------------------------

/// How long a fetched config is good for. The same number drives the
/// periodic refresh and the CDN cache-buster, so they agree.
final configFreshnessProvider = Provider<Duration>(
  (ref) => const Duration(minutes: Env.configRefreshMinutes),
);

/// The server the config comes from, chosen by the `CONFIG_SOURCE` define.
///
/// Firebase is asked for only when it actually started; a build without its
/// values falls back to the REST document rather than to nothing.
final configRemoteDataSourceProvider = Provider<ConfigRemoteDataSource>((ref) {
  final freshness = ref.watch(configFreshnessProvider);
  if (Env.configSource == ConfigSourceType.firebase &&
      ref.watch(firebaseReadyProvider)) {
    return FirebaseConfigDataSource(
      FirebaseRemoteConfig.instance,
      minimumFetchInterval: freshness,
    );
  }
  return RestConfigDataSource(
    ref.watch(configDioProvider),
    Env.configUrl,
    freshness: freshness,
    clock: ref.watch(clockProvider),
  );
});

final appConfigRepositoryProvider = Provider<AppConfigRepository>(
  (ref) => AppConfigRepositoryImpl(
    remote: ref.watch(configRemoteDataSourceProvider),
    local: ConfigLocalDataSource(ref.watch(sharedPreferencesProvider)),
    bundled: BundledConfigDataSource(rootBundle),
    clock: ref.watch(clockProvider),
  ),
);

// ---------------------------------------------------------------------------
// The config itself
// ---------------------------------------------------------------------------

/// The config in force.
///
/// Loads what is on the device first — never the network — so the app
/// draws immediately, then refreshes from the server in the background and
/// swaps the result in. Every screen reads the config through this.
final appConfigProvider = AsyncNotifierProvider<AppConfigController, AppConfig>(
  AppConfigController.new,
);

final class AppConfigController extends AsyncNotifier<AppConfig> {
  Future<Result<AppConfig>>? _inFlight;

  @override
  Future<AppConfig> build() async {
    final config = await ref.watch(appConfigRepositoryProvider).loadLastKnown();
    // After build returns, so the device copy is on screen before the
    // network is touched.
    unawaited(Future.microtask(refresh));
    return config;
  }

  /// Fetches from the server. Concurrent calls share one request.
  ///
  /// On failure the config on screen stays as it is: an outage on the
  /// config server must never blank a working app.
  Future<Result<AppConfig>> refresh() {
    return _inFlight ??= _refresh().whenComplete(() => _inFlight = null);
  }

  Future<Result<AppConfig>> _refresh() async {
    final result = await ref.read(appConfigRepositoryProvider).refresh();
    if (!ref.mounted) return result;
    switch (result) {
      case Ok(:final value):
        state = AsyncData(value);
        ref.read(configSyncFailureProvider.notifier).set(null);
      case Err(:final failure):
        ref.read(configSyncFailureProvider.notifier).set(failure);
    }
    return result;
  }
}

/// Why the last refresh failed, or null if it succeeded or none has ended.
final configSyncFailureProvider = NotifierProvider<ConfigSyncFailure, Failure?>(
  ConfigSyncFailure.new,
);

final class ConfigSyncFailure extends Notifier<Failure?> {
  @override
  Failure? build() => null;

  void set(Failure? failure) => state = failure;
}

/// The config, or the shipped fallback while the first read is in progress.
/// For providers that must always produce something.
final configOrFallbackProvider = Provider<AppConfig>(
  (ref) => ref.watch(appConfigProvider).value ?? AppConfig.fallback,
);

// ---------------------------------------------------------------------------
// Derived state — each one re-evaluates when the config or the minute changes
// ---------------------------------------------------------------------------

final activeThemeProvider = Provider<ActiveTheme>(
  (ref) => const ResolveActiveTheme()(
    ref.watch(configOrFallbackProvider),
    ref.watch(nowProvider),
  ),
);

final activeBannersProvider = Provider<List<AppBanner>>((ref) {
  final config = ref.watch(configOrFallbackProvider);
  if (!config.flag('show_banners', orElse: true)) return const [];
  return const GetActiveBanners()(config, ref.watch(nowProvider));
});

final appStatusProvider = Provider<AppStatus>(
  (ref) => const CheckAppStatus()(
    ref.watch(configOrFallbackProvider),
    current: ref.watch(currentVersionProvider),
  ),
);

/// Home sections to draw, given the ids the home screen knows.
final homeSectionsProvider = Provider.family<List<String>, Set<String>>(
  (ref, drawable) => const GetHomeSections()(
    ref.watch(configOrFallbackProvider),
    drawable: drawable,
  ),
);

// ---------------------------------------------------------------------------
// Things the reader dismissed, remembered across launches
// ---------------------------------------------------------------------------

final dismissedAnnouncementsProvider =
    NotifierProvider<DismissedAnnouncements, Set<String>>(
      DismissedAnnouncements.new,
    );

final class DismissedAnnouncements extends Notifier<Set<String>> {
  /// Enough for years of announcements; older ids are dropped first.
  static const int _keep = 50;

  @override
  Set<String> build() =>
      (ref
                  .watch(sharedPreferencesProvider)
                  .getStringList(StorageKeys.dismissedAnnouncements) ??
              const <String>[])
          .toSet();

  Future<void> dismiss(String id) async {
    if (state.contains(id)) return;
    final updated = [...state, id];
    final kept = updated.length > _keep
        ? updated.sublist(updated.length - _keep)
        : updated;
    state = kept.toSet();
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(StorageKeys.dismissedAnnouncements, kept);
  }
}

final activeAnnouncementProvider = Provider<Announcement?>(
  (ref) => const GetActiveAnnouncement()(
    ref.watch(configOrFallbackProvider),
    ref.watch(nowProvider),
    dismissed: ref.watch(dismissedAnnouncementsProvider),
  ),
);

/// The latest version a soft-update prompt was dismissed for.
final softUpdateDismissedProvider =
    NotifierProvider<SoftUpdateDismissed, AppVersion?>(SoftUpdateDismissed.new);

final class SoftUpdateDismissed extends Notifier<AppVersion?> {
  @override
  AppVersion? build() => AppVersion.tryParse(
    ref
        .watch(sharedPreferencesProvider)
        .getString(StorageKeys.softUpdateDismissedFor),
  );

  Future<void> dismiss(AppVersion version) async {
    state = version;
    await ref
        .read(sharedPreferencesProvider)
        .setString(StorageKeys.softUpdateDismissedFor, version.toString());
  }
}

/// A newer version to offer, unless that version (or a later one) was
/// already declined.
final pendingSoftUpdateProvider = Provider<AppStatusSoftUpdate?>((ref) {
  final status = ref.watch(appStatusProvider);
  if (status is! AppStatusSoftUpdate) return null;
  final declined = ref.watch(softUpdateDismissedProvider);
  if (declined != null && !(declined < status.latest)) return null;
  return status;
});

/// Whether the first-run introduction has been seen or skipped.
final onboardingSeenProvider = NotifierProvider<OnboardingSeen, bool>(
  OnboardingSeen.new,
);

final class OnboardingSeen extends Notifier<bool> {
  @override
  bool build() =>
      ref
          .watch(sharedPreferencesProvider)
          .getBool(StorageKeys.onboardingSeen) ??
      false;

  Future<void> markSeen() async {
    state = true;
    await ref
        .read(sharedPreferencesProvider)
        .setBool(StorageKeys.onboardingSeen, true);
  }
}
