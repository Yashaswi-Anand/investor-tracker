import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/constants/features.dart';
import 'package:investor/core/constants/storage_keys.dart';
import 'package:investor/core/providers/core_providers.dart';
import 'package:investor/features/app_config/data/datasources/site_display_data_source.dart';
import 'package:investor/features/app_config/domain/entities/gmp_visibility.dart';
import 'package:investor/features/app_config/presentation/providers/display_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `site_config/display`, as a stream the test feeds.
/// Like Firestore, a listener that fails is finished: listening again gets
/// a fresh stream.
final class FakeSiteDisplay implements SiteDisplayDataSource {
  StreamController<GmpVisibility> controller =
      StreamController<GmpVisibility>();
  int listens = 0;

  @override
  Stream<GmpVisibility> watchGmpVisibility() {
    listens++;
    if (listens > 1) controller = StreamController<GmpVisibility>();
    return controller.stream;
  }

  final hidden = StreamController<Set<String>>.broadcast();

  @override
  Stream<Set<String>> watchHiddenIpos() => hidden.stream;
}

Future<(ProviderContainer, SharedPreferences, FakeSiteDisplay)> setUpContainer({
  bool firebaseReady = true,
  GmpVisibility? saved,
  bool gmpFeature = true,
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.gmpVisibility: ?(saved == null
        ? null
        : jsonEncode(saved.toJson())),
  });
  final prefs = await SharedPreferences.getInstance();
  final source = FakeSiteDisplay();
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      firebaseReadyProvider.overrideWithValue(firebaseReady),
      siteDisplayDataSourceProvider.overrideWithValue(source),
      hideGmpRetryDelayProvider.overrideWithValue(Duration.zero),
      gmpFeatureProvider.overrideWithValue(gmpFeature),
    ],
  );
  addTearDown(container.dispose);
  container.listen(gmpVisibilityProvider, (_, _) {});
  return (container, prefs, source);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

GmpVisibility? savedIn(SharedPreferences prefs) {
  final raw = prefs.getString(StorageKeys.gmpVisibility);
  return raw == null
      ? null
      : GmpVisibility.fromJson(jsonDecode(raw) as Map<String, Object?>);
}

const homeOnly = GmpVisibility(home: true);

void main() {
  test('shown everywhere until anything says otherwise', () async {
    final (container, _, _) = await setUpContainer();
    expect(container.read(gmpVisibilityProvider), GmpVisibility.none);
    expect(container.read(hideGmpHomeProvider), isFalse);
  });

  test('starts from the saved answer, then follows Firestore live', () async {
    final (container, prefs, source) = await setUpContainer(
      saved: GmpVisibility.all,
    );
    // Before Firestore answers: no flash of GMP.
    expect(container.read(gmpVisibilityProvider), GmpVisibility.all);

    source.controller.add(homeOnly);
    await settle();
    expect(container.read(gmpVisibilityProvider), homeOnly);
    expect(savedIn(prefs), homeOnly);

    source.controller.add(GmpVisibility.none);
    await settle();
    expect(container.read(gmpVisibilityProvider), GmpVisibility.none);
    expect(savedIn(prefs), GmpVisibility.none);
  });

  test('each page provider reads its own switch', () async {
    final (container, _, source) = await setUpContainer();
    source.controller.add(const GmpVisibility(carousel: true, ipoDetail: true));
    await settle();
    expect(container.read(hideGmpHomeProvider), isFalse);
    expect(container.read(hideGmpCarouselProvider), isTrue);
    expect(container.read(hideGmpIpoListProvider), isFalse);
    expect(container.read(hideGmpIpoDetailProvider), isTrue);
  });

  test('an error keeps the saved answer and listens again', () async {
    final (container, _, source) = await setUpContainer(
      saved: GmpVisibility.all,
    );
    await settle();
    expect(source.listens, 1);
    source.controller.addError(Exception('permission-denied'));
    await settle();
    await settle();
    // Not flipped back to GMP by a failure...
    expect(container.read(gmpVisibilityProvider), GmpVisibility.all);
    // ...and a new listener picks up the next change.
    expect(source.listens, 2);
    source.controller.add(GmpVisibility.none);
    await settle();
    expect(container.read(gmpVisibilityProvider), GmpVisibility.none);
  });

  test('an error before any answer, with nothing saved, shows GMP', () async {
    final (container, _, source) = await setUpContainer();
    source.controller.addError(Exception('permission-denied'));
    await settle();
    expect(container.read(gmpVisibilityProvider), GmpVisibility.none);
  });

  test('GMP off in the build: hidden everywhere, Firestore never asked', () async {
    // The owner's switches say "show", and so does the saved copy.
    final (container, prefs, source) = await setUpContainer(
      saved: GmpVisibility.none,
      gmpFeature: false,
    );
    source.controller.add(GmpVisibility.none);
    await settle();
    expect(container.read(gmpVisibilityProvider), GmpVisibility.all);
    expect(container.read(hideGmpHomeProvider), isTrue);
    expect(container.read(hideGmpCarouselProvider), isTrue);
    expect(container.read(hideGmpIpoListProvider), isTrue);
    expect(container.read(hideGmpIpoDetailProvider), isTrue);
    expect(source.listens, 0);
    // The owner's saved choice is left alone for when GMP comes back.
    expect(savedIn(prefs), GmpVisibility.none);
  });

  test('GMP off in the build hides it without Firebase too', () async {
    final (container, _, _) = await setUpContainer(
      firebaseReady: false,
      gmpFeature: false,
    );
    expect(container.read(gmpVisibilityProvider), GmpVisibility.all);
  });

  test('the shipped build has GMP off', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(Features.gmp, isFalse);
    expect(container.read(gmpFeatureProvider), isFalse);
  });

  test('without Firebase GMP shows and Firestore is never asked', () async {
    final (container, _, source) = await setUpContainer(
      firebaseReady: false,
      saved: GmpVisibility.all,
    );
    await settle();
    expect(container.read(gmpVisibilityProvider), GmpVisibility.none);
    expect(container.read(hideGmpIpoDetailProvider), isFalse);
    expect(source.listens, 0);
  });
}
