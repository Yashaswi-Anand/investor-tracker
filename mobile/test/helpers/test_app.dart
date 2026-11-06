import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/app.dart';
import 'package:investor/core/constants/storage_keys.dart';
import 'package:investor/core/errors/failure.dart';
import 'package:investor/core/platform/launcher_icon_service.dart';
import 'package:investor/core/providers/core_providers.dart';
import 'package:investor/core/result/result.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:investor/features/app_config/presentation/providers/app_config_providers.dart';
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

PackageInfo packageInfo({String version = '1.0.0'}) => PackageInfo(
  appName: 'Investor',
  packageName: 'com.socialriser.investor',
  version: version,
  buildNumber: '1',
);

/// Pumps the whole app on [config], offline, with onboarding already seen
/// unless [onboardingSeen] says otherwise.
Future<FakeConfigRepository> pumpInvestorApp(
  WidgetTester tester, {
  required AppConfig config,
  Result<AppConfig>? refreshResult,
  String version = '1.0.0',
  bool onboardingSeen = true,
  DateTime? now,
  Map<String, Object> prefs = const {},
  Locale? locale,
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
        packageInfoProvider.overrideWithValue(packageInfo(version: version)),
        appConfigRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(() => clock),
        remoteFontsEnabledProvider.overrideWithValue(false),
        networkImagesEnabledProvider.overrideWithValue(false),
        launcherIconServiceProvider.overrideWithValue(
          FakeLauncherIconService(),
        ),
      ],
      child: const InvestorApp(),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}
