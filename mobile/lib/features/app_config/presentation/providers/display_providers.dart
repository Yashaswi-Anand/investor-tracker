import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/features.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/site_display_data_source.dart';
import '../../domain/entities/gmp_visibility.dart';

/// Whether the app shows GMP at all ([Features.gmp]). A provider so a test
/// can turn it on; in the app it is the compile-time flag.
final gmpFeatureProvider = Provider<bool>((ref) => Features.gmp);

final siteDisplayDataSourceProvider = Provider<SiteDisplayDataSource>(
  (ref) => FirestoreSiteDisplayDataSource(),
);

/// How long to wait before listening again after Firestore drops the
/// listener. Doubles on each failure in a row, up to five minutes.
final hideGmpRetryDelayProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 15),
);

/// The site owner's "Replace GMP with subscription" switches, live from
/// Firestore. Each answer is remembered on the device, so the next launch
/// starts from it instead of flashing GMP until Firestore replies.
///
/// A Firestore listener that fails (permission denied while rules are being
/// published, a network fault) ends for good. Without listening again the
/// app would ignore every later flip until it was restarted, so an error is
/// followed by a fresh listen after a short wait; meanwhile the last known
/// answer stays in force.
final remoteGmpVisibilityProvider = StreamProvider<GmpVisibility>((ref) {
  if (!ref.watch(firebaseReadyProvider)) {
    return Stream.value(GmpVisibility.none);
  }
  final prefs = ref.watch(sharedPreferencesProvider);
  final source = ref.watch(siteDisplayDataSourceProvider);
  final firstDelay = ref.watch(hideGmpRetryDelayProvider);
  return _listenWithRetry(source.watchGmpVisibility, firstDelay).map((
    visibility,
  ) {
    if (_saved(prefs) != visibility) {
      unawaited(
        prefs.setString(
          StorageKeys.gmpVisibility,
          jsonEncode(visibility.toJson()),
        ),
      );
    }
    return visibility;
  });
});

/// The copy saved on the device, or null if there is none or it is
/// unreadable.
GmpVisibility? _saved(SharedPreferences prefs) {
  final raw = prefs.getString(StorageKeys.gmpVisibility);
  if (raw == null) return null;
  try {
    final json = jsonDecode(raw);
    return json is Map<String, Object?> ? GmpVisibility.fromJson(json) : null;
  } on FormatException {
    return null;
  }
}

Stream<T> _listenWithRetry<T>(
  Stream<T> Function() open,
  Duration firstDelay,
) async* {
  const longest = Duration(minutes: 5);
  var delay = firstDelay;
  while (true) {
    try {
      await for (final value in open()) {
        delay = firstDelay;
        yield value;
      }
      return;
    } on Object {
      // Listen again below.
    }
    await Future<void>.delayed(delay);
    delay = delay * 2 > longest ? longest : delay * 2;
  }
}

/// Where GMP is hidden, page by page, with subscription in its place.
///
/// Until Firestore answers (and while it is being asked again after an
/// error): the last answer saved on the device. Without Firebase: shown
/// everywhere, so the app reads as it always has.
///
/// With GMP switched off in the build ([gmpFeatureProvider]) it is hidden on
/// every page and the site owner's switches are not consulted.
final gmpVisibilityProvider = Provider<GmpVisibility>((ref) {
  if (!ref.watch(gmpFeatureProvider)) return GmpVisibility.all;
  if (!ref.watch(firebaseReadyProvider)) return GmpVisibility.none;
  final remote = ref.watch(remoteGmpVisibilityProvider);
  if (remote.hasError) return GmpVisibility.none;
  return remote.value ??
      _saved(ref.read(sharedPreferencesProvider)) ??
      GmpVisibility.none;
});

/// Home: the top card and the "Live and upcoming" IPO cards.
final hideGmpHomeProvider = Provider<bool>(
  (ref) => ref.watch(gmpVisibilityProvider.select((v) => v.home)),
);

/// Home's carousel: "High Rated" by subscription instead of "High GMP".
final hideGmpCarouselProvider = Provider<bool>(
  (ref) => ref.watch(gmpVisibilityProvider.select((v) => v.carousel)),
);

/// The IPO list page: its cards and the GMP sorts.
final hideGmpIpoListProvider = Provider<bool>(
  (ref) => ref.watch(gmpVisibilityProvider.select((v) => v.ipoList)),
);

/// One IPO's page: GMP figure, listing estimate, history and share line.
final hideGmpIpoDetailProvider = Provider<bool>(
  (ref) => ref.watch(gmpVisibilityProvider.select((v) => v.ipoDetail)),
);

/// The IPOs the site owner has hidden, live from Firestore
/// (`site_config/hidden_ipos`). Remembered on the device like the GMP
/// switches, so a hidden IPO does not flash back in on the next launch.
final remoteHiddenIposProvider = StreamProvider<Set<String>>((ref) {
  if (!ref.watch(firebaseReadyProvider)) return Stream.value(const {});
  final prefs = ref.watch(sharedPreferencesProvider);
  final source = ref.watch(siteDisplayDataSourceProvider);
  final firstDelay = ref.watch(hideGmpRetryDelayProvider);
  return _listenWithRetry(source.watchHiddenIpos, firstDelay).map((slugs) {
    final saved = _savedHidden(prefs);
    if (saved == null ||
        saved.length != slugs.length ||
        !saved.containsAll(slugs)) {
      unawaited(prefs.setStringList(StorageKeys.hiddenIpos, slugs.toList()));
    }
    return slugs;
  });
});

Set<String>? _savedHidden(SharedPreferences prefs) {
  final list = prefs.getStringList(StorageKeys.hiddenIpos);
  return list?.toSet();
}

/// Slugs to leave out of every list, carousel, summary and detail screen.
///
/// Until Firestore answers: the copy saved on the device. Without Firebase,
/// or after an error with nothing saved: nothing is hidden.
final hiddenIpoSlugsProvider = Provider<Set<String>>((ref) {
  if (!ref.watch(firebaseReadyProvider)) return const {};
  final remote = ref.watch(remoteHiddenIposProvider);
  return remote.value ??
      _savedHidden(ref.read(sharedPreferencesProvider)) ??
      const {};
});
