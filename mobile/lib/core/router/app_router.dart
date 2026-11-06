import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/env.dart';
import '../../features/app_config/presentation/pages/status_pages.dart';
import '../../features/app_config/presentation/providers/app_config_providers.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import 'route_paths.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// The router, built once. Redirects read providers on demand and are
/// re-run through [GoRouter.refresh] when what they read changes, so the
/// router is never rebuilt and navigation state is never lost.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RoutePaths.home,
    debugLogDiagnostics: !Env.isProduction && kDebugMode,
    redirect: (context, state) {
      final seen = ref.read(onboardingSeenProvider);
      final enabled = ref
          .read(configOrFallbackProvider)
          .flag('show_onboarding', orElse: true);
      final atOnboarding = state.matchedLocation == RoutePaths.onboarding;
      final needed = enabled && !seen;
      if (needed && !atOnboarding) return RoutePaths.onboarding;
      if (!needed && atOnboarding) return RoutePaths.home;
      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
    ],
    errorBuilder: (context, state) => NotFoundPage(
      onHome: () => GoRouter.of(context).go(RoutePaths.home),
      onOpenWebsite: () => unawaited(
        launchUrl(
          Uri.parse(Env.websiteUrl).replace(path: state.uri.path),
          mode: LaunchMode.inAppBrowserView,
        ),
      ),
    ),
  );

  void reevaluate(Object? _, Object? _) => router.refresh();
  ref
    ..listen(onboardingSeenProvider, reevaluate)
    ..listen(
      configOrFallbackProvider.select(
        (c) => c.flag('show_onboarding', orElse: true),
      ),
      reevaluate,
    )
    ..onDispose(router.dispose);
  return router;
});
