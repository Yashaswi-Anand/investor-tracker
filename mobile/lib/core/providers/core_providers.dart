import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/env.dart';
import '../constants/app_constants.dart';
import '../network/dio_client.dart';
import '../platform/launcher_icon_service.dart';
import '../utils/app_version.dart';

/// Turns off Riverpod's automatic retry for a provider whose requests
/// already retry inside Dio. Stacked, the two meant ten more rounds of
/// timed-out requests behind a spinner, instead of an error with a button.
Duration? noAutoRetry(int retryCount, Object error) => null;

/// Opened in `main` before the first frame and injected with an override,
/// so no provider has to be async just to read a preference.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPreferencesProvider was not overridden.'),
);

final packageInfoProvider = Provider<PackageInfo>(
  (ref) => throw StateError('packageInfoProvider was not overridden.'),
);

/// Whether Firebase started. False until the per-platform values are filled
/// in `env/*.json`; everything Firebase-backed checks this first.
final firebaseReadyProvider = Provider<bool>((ref) => false);

/// The clock, injectable so tests can stand on a festival's first day.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current time, re-emitted every [AppConstants.scheduleTick].
///
/// Everything scheduled — banners, festival themes, announcements — reads
/// this rather than `DateTime.now()`, so a window opening at midnight takes
/// effect within a minute and without a restart.
final nowProvider = NotifierProvider<NowNotifier, DateTime>(NowNotifier.new);

final class NowNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    final timer = Timer.periodic(AppConstants.scheduleTick, (_) {
      state = clock();
    });
    ref.onDispose(timer.cancel);
    return clock();
  }
}

/// This build's version, as the update gate compares it.
final currentVersionProvider = Provider<AppVersion?>(
  (ref) => AppVersion.tryParse(ref.watch(packageInfoProvider).version),
);

/// HTTP client for the config document. Carries no credentials.
final configDioProvider = Provider<Dio>((ref) {
  final dio = buildDio();
  ref.onDispose(dio.close);
  return dio;
});

/// HTTP client for the IPO database. Carries the public, read-only anon
/// key — the one the website ships to every browser — and nothing else.
final supabaseDioProvider = Provider<Dio>((ref) {
  final dio = buildDio(
    // Empty when analysed without defines, which the lint reads as the
    // default; it is the project URL in every real build.
    // ignore: avoid_redundant_argument_values
    baseUrl: Env.supabaseUrl,
    headers: {
      'apikey': Env.supabaseAnonKey,
      'Authorization': 'Bearer ${Env.supabaseAnonKey}',
      'Accept': 'application/json',
    },
  );
  ref.onDispose(dio.close);
  return dio;
});

/// Whether fonts may be fetched from Google Fonts. Off in widget tests,
/// which have no network.
final remoteFontsEnabledProvider = Provider<bool>((ref) => true);

/// Whether images may be loaded from the network. Off in widget tests.
final networkImagesEnabledProvider = Provider<bool>((ref) => true);

final launcherIconServiceProvider = Provider<LauncherIconService>(
  (ref) => const MethodChannelLauncherIconService(),
);
