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

/// The languages the app is translated into, each named in itself so a
/// reader can find their own whatever language the app is showing now.
const appLanguages = <(String, String)>[
  ('en', 'English'),
  ('hi', 'हिन्दी'),
  ('bn', 'বাংলা'),
  ('gu', 'ગુજરાતી'),
  ('kn', 'ಕನ್ನಡ'),
  ('ml', 'മലയാളം'),
  ('mr', 'मराठी'),
  ('pa', 'ਪੰਜਾਬੀ'),
  ('ta', 'தமிழ்'),
  ('te', 'తెలుగు'),
];

/// The reader's language, saved on this phone. `null` follows the phone.
final languageChoiceProvider = NotifierProvider<LanguageChoice, String?>(
  LanguageChoice.new,
);

final class LanguageChoice extends Notifier<String?> {
  @override
  String? build() {
    final saved = ref
        .watch(sharedPreferencesProvider)
        .getString(StorageKeys.language);
    return appLanguages.any((l) => l.$1 == saved) ? saved : null;
  }

  /// A language code from [appLanguages], or null to follow the phone.
  void set(String? code) {
    state = code;
    final prefs = ref.read(sharedPreferencesProvider);
    unawaited(
      code == null
          ? prefs.remove(StorageKeys.language)
          : prefs.setString(StorageKeys.language, code),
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
