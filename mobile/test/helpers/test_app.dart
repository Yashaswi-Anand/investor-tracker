import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/app.dart';
import 'package:investor/core/constants/storage_keys.dart';
import 'package:investor/core/errors/failure.dart';
import 'package:investor/core/platform/launcher_icon_service.dart';
import 'package:investor/core/providers/core_providers.dart';
import 'package:investor/core/result/result.dart';
import 'package:investor/core/widgets/motion.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/domain/entities/gmp_visibility.dart';
import 'package:investor/features/app_config/domain/entities/play_update.dart';
import 'package:investor/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:investor/features/app_config/domain/services/play_update_service.dart';
import 'package:investor/features/app_config/presentation/providers/app_config_providers.dart';
import 'package:investor/features/app_config/presentation/providers/display_providers.dart';
import 'package:investor/features/app_config/presentation/providers/play_update_providers.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/domain/repositories/ipo_repository.dart';
import 'package:investor/features/ipo/presentation/providers/ipo_providers.dart';
import 'package:investor/features/news/domain/entities/news_article.dart';
import 'package:investor/features/news/domain/repositories/news_repository.dart';
import 'package:investor/features/news/presentation/providers/news_providers.dart';
import 'package:investor/features/notifications/presentation/notification_providers.dart';
import 'package:investor/features/settings/presentation/settings_providers.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A repository that answers from memory.
final class FakeConfigRepository implements AppConfigRepository {
  FakeConfigRepository(this.lastKnown, {Result<AppConfig>? refreshResult})
    : refreshResult =
          refreshResult ?? const Err(NetworkFailure('offline in tests'));

  AppConfig lastKnown;
  Result<AppConfig> refreshResult;
  int refreshCalls = 0;

  @override
  Future<AppConfig> loadLastKnown() async => lastKnown;

  @override
  Future<Result<AppConfig>> refresh() async {
    refreshCalls++;
    return refreshResult;
  }
}

/// Records icon changes instead of calling the platform.
final class FakeLauncherIconService implements LauncherIconService {
  final List<String> applied = [];

  @override
  Future<bool> isSupported() async => true;

  @override
  Future<String?> current() async => applied.isEmpty ? 'default' : applied.last;

  @override
  Future<bool> apply(String name) async {
    applied.add(name);
    return true;
  }
}

/// Google Play's in-app updates, scripted. Counts every call.
final class FakePlayUpdateService implements PlayUpdateService {
  FakePlayUpdateService({
    this.info = const PlayUpdateInfo(),
    this.checkError,
    this.immediateOutcome = PlayUpdateOutcome.success,
    this.flexibleOutcome = PlayUpdateOutcome.success,
  });

  PlayUpdateInfo info;

  /// Thrown by [check] when set, as Play does for a sideloaded build.
  Object? checkError;
  PlayUpdateOutcome immediateOutcome;
  PlayUpdateOutcome flexibleOutcome;

  int checks = 0;
  int immediateCalls = 0;
  int flexibleCalls = 0;
  int completeCalls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<PlayUpdateInfo> check() async {
    checks++;
    final error = checkError;
    if (error != null) throw error;
    return info;
  }

  @override
  Future<PlayUpdateOutcome> performImmediateUpdate() async {
    immediateCalls++;
    return immediateOutcome;
  }

  @override
  Future<PlayUpdateOutcome> startFlexibleUpdate() async {
    flexibleCalls++;
    return flexibleOutcome;
  }

  @override
  Future<bool> completeFlexibleUpdate() async {
    completeCalls++;
    return true;
  }
}

/// IPO data from memory. Every call can be made to fail.
final class FakeIpoRepository implements IpoRepository {
  FakeIpoRepository({
    this.ipos = const [],
    this.details = const {},
    this.gmpHistory = const {},
    this.snapshots = const [],
    this.fail = false,
    this.fromCache = false,
  });

  List<Ipo> ipos;
  Map<String, Ipo> details;
  Map<String, List<GmpPoint>> gmpHistory;
  List<GmpSnapshot> snapshots;
  bool fail;
  bool fromCache;

  /// How many times a GMP history was asked for.
  int gmpHistoryCalls = 0;
  int gmpSnapshotCalls = 0;

  static const Failure _offline = NetworkFailure('offline in tests');

  @override
  Future<Result<IpoListSnapshot>> getIpos() async => fail
      ? const Err(_offline)
      : Ok(
          IpoListSnapshot(
            ipos: ipos,
            fetchedAt: DateTime.utc(2026, 11, 8, 4),
            fromCache: fromCache,
          ),
        );

  @override
  Future<Result<Ipo>> getIpo(String slug) async {
    if (fail) return const Err(_offline);
    final ipo =
        details[slug] ?? ipos.where((ipo) => ipo.slug == slug).firstOrNull;
    return ipo == null
        ? const Err(ServerFailure('No such IPO.', statusCode: 404))
        : Ok(ipo);
  }

  @override
  Future<Result<List<GmpPoint>>> getGmpHistory(String slug) async {
    gmpHistoryCalls++;
    return fail ? const Err(_offline) : Ok(gmpHistory[slug] ?? const []);
  }

  @override
  Future<Result<List<SubscriptionPoint>>> getSubscriptionHistory(
    String slug,
  ) async => fail ? const Err(_offline) : const Ok([]);

  @override
  Future<Result<List<GmpSnapshot>>> getRecentGmpSnapshots() async {
    gmpSnapshotCalls++;
    return fail ? const Err(_offline) : Ok(snapshots);
  }
}

/// Articles from memory.
final class FakeNewsRepository implements NewsRepository {
  FakeNewsRepository({this.articles = const [], this.fail = false});

  List<NewsArticle> articles;
  bool fail;

  @override
  Future<Result<NewsFeed>> getNews() async => fail
      ? const Err(NetworkFailure('offline in tests'))
      : Ok(
          NewsFeed(articles: articles, fetchedAt: DateTime.utc(2026, 11, 8, 4)),
        );
}

PackageInfo packageInfo({String version = '1.0.0'}) => PackageInfo(
  appName: 'IPO Investor',
  packageName: 'com.socialriser.investor',
  version: version,
  buildNumber: '1',
);

/// Pumps the whole app on [config], offline, with onboarding already seen
/// unless [onboardingSeen] says otherwise. [gmpVisibility] stands in for the
/// site owner's "Replace GMP with subscription" switches; no Firebase is
/// touched.
Future<FakeConfigRepository> pumpInvestorApp(
  WidgetTester tester, {
  required AppConfig config,
  Result<AppConfig>? refreshResult,
  String version = '1.0.0',
  bool onboardingSeen = true,
  DateTime? now,
  Map<String, Object> prefs = const {},
  Locale? locale,
  FakeIpoRepository? ipoRepository,
  FakeNewsRepository? newsRepository,
  Duration splashMinDuration = Duration.zero,
  PlayUpdateService playUpdateService = const NoopPlayUpdateService(),
  GmpVisibility gmpVisibility = GmpVisibility.none,
  // The build's GMP switch (Features.gmp). On here so the GMP screens stay
  // under test; pass false to see the app as it ships, where the real
  // gmpVisibilityProvider hides GMP on every page and [gmpVisibility] is
  // not consulted.
  bool gmpFeature = true,
  Set<String> hiddenIpos = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.onboardingSeen: onboardingSeen,
    ...prefs,
  });
  final preferences = await SharedPreferences.getInstance();
  final repository = FakeConfigRepository(config, refreshResult: refreshResult);
  final clock = now ?? DateTime.utc(2026, 6, 1, 6);

  if (locale != null) {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        // Decorative loops never settle; tests see the still picture.
        ambientMotionProvider.overrideWithValue(false),
        packageInfoProvider.overrideWithValue(packageInfo(version: version)),
        appConfigRepositoryProvider.overrideWithValue(repository),
        ipoRepositoryProvider.overrideWithValue(
          ipoRepository ?? FakeIpoRepository(),
        ),
        newsRepositoryProvider.overrideWithValue(
          newsRepository ?? FakeNewsRepository(),
        ),
        clockProvider.overrideWithValue(() => clock),
        alertHistoryProvider.overrideWith((ref) async => const []),
        splashMinDurationProvider.overrideWithValue(splashMinDuration),
        remoteFontsEnabledProvider.overrideWithValue(false),
        networkImagesEnabledProvider.overrideWithValue(false),
        liveQuotesEnabledProvider.overrideWithValue(false),
        launcherIconServiceProvider.overrideWithValue(
          FakeLauncherIconService(),
        ),
        playUpdateServiceProvider.overrideWithValue(playUpdateService),
        gmpFeatureProvider.overrideWithValue(gmpFeature),
        if (gmpFeature) gmpVisibilityProvider.overrideWithValue(gmpVisibility),
        hiddenIpoSlugsProvider.overrideWithValue(hiddenIpos),
      ],
      child: const InvestorApp(),
    ),
  );
  // The splash's progress bar never settles; a caller testing the splash
  // pumps time itself.
  if (splashMinDuration == Duration.zero) await tester.pumpAndSettle();
  return repository;
}
