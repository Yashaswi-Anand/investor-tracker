import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/env.dart';
import '../../features/ads/leave_ad.dart';
import '../../features/app_config/presentation/pages/status_pages.dart';
import '../../features/app_config/presentation/providers/app_config_providers.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/ipo/presentation/pages/ipo_detail_page.dart';
import '../../features/ipo/presentation/pages/ipo_list_page.dart';
import '../../features/news/presentation/pages/news_article_page.dart';
import '../../features/news/presentation/pages/news_page.dart';
import '../../features/notifications/presentation/notification_history_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../l10n/gen/app_localizations.dart';
import '../errors/error_reporter.dart';
import '../widgets/animated_nav_bar.dart';
import '../widgets/motion.dart';
import '../widgets/nav_glyphs.dart';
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
      // Onboarding only interrupts a launch from the home screen. A link to
      // an IPO opens that IPO — the reader came for it, not for slides.
      final atHome = state.matchedLocation == RoutePaths.home;
      final needed = enabled && !seen;
      if (needed && atHome) return RoutePaths.onboarding;
      if (!needed && atOnboarding) return RoutePaths.home;
      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: RoutePaths.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: RoutePaths.notificationSettings,
        redirect: (context, state) => RoutePaths.settings,
      ),
      GoRoute(
        path: RoutePaths.notificationHistory,
        builder: (context, state) => const NotificationHistoryPage(),
      ),
      // The tabs keep their own stacks and scroll positions.
      StatefulShellRoute(
        builder: (context, state, shell) => _TabScaffold(shell: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            _TabSwitcher(index: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.ipos,
                builder: (context, state) => const IpoListPage(),
                routes: [
                  // Over the tabs, full screen: a detail is a destination
                  // of its own, reached from home, the list or a link.
                  GoRoute(
                    path: ':slug',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => LeaveAd(
                      child: IpoDetailPage(slug: state.pathParameters['slug']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.news,
                builder: (context, state) => const NewsPage(),
                routes: [
                  // Full screen over the tabs, like an IPO's detail.
                  GoRoute(
                    path: ':slug',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        NewsArticlePage(slug: state.pathParameters['slug']!),
                  ),
                ],
              ),
            ],
          ),
        ],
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

  // An error report says which screen it happened on.
  void noteScreen() => ErrorReporter.currentScreen =
      router.routerDelegate.currentConfiguration.uri.path;
  router.routerDelegate.addListener(noteScreen);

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

class _TabScaffold extends StatefulWidget {
  const _TabScaffold({required this.shell});

  final StatefulNavigationShell shell;

  @override
  State<_TabScaffold> createState() => _TabScaffoldState();
}

class _TabScaffoldState extends State<_TabScaffold> {
  final _autoHide = GlobalKey<NavBarAutoHideState>();

  @override
  void didUpdateWidget(_TabScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new tab starts with the bar in view, whatever the last one did.
    if (oldWidget.shell.currentIndex != widget.shell.currentIndex) {
      _autoHide.currentState?.show();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shell = widget.shell;
    return NavBarAutoHide(
      key: _autoHide,
      builder: (context, visibility) => AnimatedNavBar(
        visibility: visibility,
        selectedIndex: shell.currentIndex,
        // Tapping the tab you are on returns it to its first screen.
        onSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        items: [
          NavItem(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            glyph: NavGlyph.home,
            label: l10n.navHome,
          ),
          NavItem(
            icon: Icons.view_list_outlined,
            selectedIcon: Icons.view_list_rounded,
            glyph: NavGlyph.ipos,
            label: l10n.navIpos,
          ),
          NavItem(
            icon: Icons.newspaper_outlined,
            selectedIcon: Icons.newspaper_rounded,
            glyph: NavGlyph.news,
            label: l10n.navNews,
          ),
        ],
      ),
      child: shell,
    );
  }
}

/// The tabs, each keeping its own state; the one arriving fades and
/// rises in.
class _TabSwitcher extends StatefulWidget {
  const _TabSwitcher({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<_TabSwitcher> createState() => _TabSwitcherState();
}

class _TabSwitcherState extends State<_TabSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.medium,
    value: 1,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Motion.enter,
  );
  late final Animation<Offset> _rise = Tween(
    begin: const Offset(0, 0.02),
    end: Offset.zero,
  ).animate(_fade);

  @override
  void didUpdateWidget(_TabSwitcher old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !Motion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IndexedStack(
    index: widget.index,
    children: [
      for (final (i, child) in widget.children.indexed)
        TickerMode(
          enabled: i == widget.index,
          // The same wrappers for every tab, so no tab loses its state
          // when it stops or starts being the current one.
          child: FadeTransition(
            opacity: i == widget.index ? _fade : kAlwaysCompleteAnimation,
            child: SlideTransition(
              position: i == widget.index
                  ? _rise
                  : const AlwaysStoppedAnimation(Offset.zero),
              child: child,
            ),
          ),
        ),
    ],
  );
}
