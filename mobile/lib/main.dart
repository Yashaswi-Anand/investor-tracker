import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'config/firebase_setup.dart';
import 'core/errors/error_reporter.dart';
import 'core/providers/core_providers.dart';

/// Run with a flavour's defines, e.g.
/// `flutter run --flavor dev --dart-define-from-file=env/dev.json`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Three independent reads, in parallel, before the first frame. None
  // touches the network, so a launch offline is as fast as one online.
  final (prefs, packageInfo, firebaseReady) = await (
    SharedPreferences.getInstance(),
    PackageInfo.fromPlatform(),
    initFirebase(),
  ).wait;

  // Uncaught errors go to the admin error log on the website
  // (/configuration?tab=errors). Release builds only, and only with Firebase.
  ErrorReporter.install(
    firebaseReady: firebaseReady,
    version: '${packageInfo.version}+${packageInfo.buildNumber}',
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        packageInfoProvider.overrideWithValue(packageInfo),
        firebaseReadyProvider.overrideWithValue(firebaseReady),
      ],
      child: const InvestorApp(),
    ),
  );
}
