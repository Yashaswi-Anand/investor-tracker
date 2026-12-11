import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/storage_keys.dart';
import '../../../core/providers/core_providers.dart';

/// The reader's light/dark choice, saved on this phone.
///
/// `null` until they pick one: the server's theme (normally "follow the
/// phone") decides. Once picked, their choice wins over the server's.
final themeModeChoiceProvider = NotifierProvider<ThemeModeChoice, ThemeMode?>(
  ThemeModeChoice.new,
);

final class ThemeModeChoice extends Notifier<ThemeMode?> {
  @override
  ThemeMode? build() {
    final saved = ref
        .watch(sharedPreferencesProvider)
        .getString(StorageKeys.themeMode);
    return ThemeMode.values.where((m) => m.name == saved).firstOrNull;
  }

  void set(ThemeMode mode) {
    state = mode;
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(StorageKeys.themeMode, mode.name),
    );
  }
}

/// How long the splash stays at least, on a cold start. Tests set zero.
final splashMinDurationProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 1700),
);

/// False until [splashMinDurationProvider] has passed since launch.
final splashElapsedProvider = NotifierProvider<SplashElapsed, bool>(
  SplashElapsed.new,
);

final class SplashElapsed extends Notifier<bool> {
  @override
  bool build() {
    final wait = ref.watch(splashMinDurationProvider);
    if (wait <= Duration.zero) return true;
    final timer = Timer(wait, () => state = true);
    ref.onDispose(timer.cancel);
    return false;
  }
}
