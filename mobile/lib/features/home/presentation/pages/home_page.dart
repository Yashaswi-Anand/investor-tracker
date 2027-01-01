import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/env.dart';
import '../../../../core/result/result.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/widgets/failure_text.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../app_config/presentation/providers/app_config_providers.dart';
import '../../../app_config/presentation/providers/display_providers.dart';
import '../../../app_config/presentation/providers/remote_text.dart';
import '../../../app_config/presentation/widgets/banner_carousel.dart';
import '../../../app_config/presentation/widgets/home_prompts.dart';
import '../../../app_config/presentation/widgets/remote_logo.dart';
import '../../../ipo/presentation/providers/ipo_providers.dart';
import '../../../ipo/presentation/widgets/home_ipo_sections.dart';
import '../../../ipo/presentation/widgets/hot_ipo_slide.dart';
import '../../../news/presentation/providers/news_providers.dart';
import '../../../news/presentation/widgets/news_sections.dart';
import '../widgets/quick_links.dart';

/// Section ids the home screen can draw, as the config names them.
abstract final class HomeSectionIds {
  static const String banners = 'banners';
  static const String marketSummary = 'market_summary';
  static const String liveIpos = 'live_ipos';
  static const String recentlyListed = 'recently_listed';
  static const String news = 'news';
  static const String quickLinks = 'quick_links';

  static const Set<String> drawable = {
    banners,
    marketSummary,
    liveIpos,
    recentlyListed,
    news,
    quickLinks,
  };

  /// Used only when a config lists no sections at all.
  static const List<String> defaults = [
    banners,
    marketSummary,
    liveIpos,
    recentlyListed,
    news,
    quickLinks,
  ];
}

/// The sections to draw, in the server's order.
final visibleHomeSectionsProvider = Provider<List<String>>((ref) {
  final listed = ref.watch(
    configOrFallbackProvider.select((c) => c.homeSections.isNotEmpty),
  );
  if (!listed) return HomeSectionIds.defaults;
  return ref.watch(homeSectionsProvider(HomeSectionIds.drawable));
});

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  /// The body, the live section, and the toggle inside it: enough to tell
  /// when the toggle has scrolled away while its list is still on screen.
  final _bodyKey = GlobalKey();
  final _sectionKey = GlobalKey();
  final _toggleKey = GlobalKey();

  /// Whether the pinned copy of the toggle is showing.
  bool _pinned = false;

  /// The pinned copy's height, padding included. The pin lets go once the
  /// section's last card would slide under it.
  static const double _pinnedHeight = 64;

  /// The gap between the app bar and the pinned toggle.
  static const double _pinnedTop = 2;

  void _checkPin() {
    final body = _bodyKey.currentContext?.findRenderObject() as RenderBox?;
    final toggle = _toggleKey.currentContext?.findRenderObject() as RenderBox?;
    final section =
        _sectionKey.currentContext?.findRenderObject() as RenderBox?;
    var pinned = false;
    if (body != null &&
        toggle != null &&
        section != null &&
        toggle.attached &&
        section.attached &&
        toggle.hasSize &&
        section.hasSize) {
      final toggleTop = toggle.localToGlobal(Offset.zero, ancestor: body).dy;
      final sectionBottom = section
          .localToGlobal(Offset(0, section.size.height), ancestor: body)
          .dy;
      pinned = toggleTop < _pinnedTop && sectionBottom > _pinnedHeight + 24;
    }
    if (pinned != _pinned) setState(() => _pinned = pinned);
  }

  void _checkPinAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkPin();
      });

  @override
  Widget build(BuildContext context) {
    // Switching board changes how long the section is, which can end the pin
    // without any scrolling.
    ref.listen(homeBoardProvider, (_, _) => _checkPinAfterLayout());
    final l10n = AppLocalizations.of(context);
    final sections = ref.watch(visibleHomeSectionsProvider);
    final banners = ref.watch(activeBannersProvider);
    // Open and upcoming issues ride in the same carousel, after the server's
    // banners. With none of either, the latest listings take their place.
    final today = ref.watch(istTodayProvider);
    final hideGmp = ref.watch(hideGmpCarouselProvider);
    final hot = [
      // While GMP is hidden the most subscribed open issue comes first.
      for (final (index, ipo) in ref.watch(hotIposProvider).indexed)
        hotIpoSlide(
          context,
          ipo,
          today,
          hideGmp: hideGmp,
          mostSubscribed: hideGmp && index == 0,
        ),
      for (final ipo in ref.watch(listedSlidesProvider))
        listedIpoSlide(context, ipo),
    ];
    // About the IPOs, which are what people read here. The config (colours,
    // banners) failing to refresh changes nothing worth a warning, and saying
    // "saved content" over fresh figures was untrue.
    final stale = ref.watch(
      ipoListProvider.select((list) => list.value?.fromCache ?? false),
    );

    final children = <Widget>[
      if (stale) _StaleNotice(text: l10n.staleConfig),
      for (final id in sections)
        switch (id) {
          HomeSectionIds.banners when banners.isNotEmpty || hot.isNotEmpty =>
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: BannerCarousel(banners: banners, slides: hot),
            ),
          HomeSectionIds.marketSummary => const MarketSummarySection(),
          HomeSectionIds.liveIpos => KeyedSubtree(
            key: _sectionKey,
            child: LiveIposSection(toggleKey: _toggleKey),
          ),
          HomeSectionIds.recentlyListed => const RecentlyListedSection(),
          HomeSectionIds.news => const HomeNewsSection(),
          HomeSectionIds.quickLinks => const QuickLinks(),
          _ => const SizedBox.shrink(),
        },
    ];

    return HomePrompts(
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 16,
          actions: [
            _HeaderAction(
              tooltip: l10n.notifHistoryTooltip,
              icon: Icons.notifications_none_rounded,
              onPressed: () => context.push(RoutePaths.notificationHistory),
            ),
            const SizedBox(width: 8),
            _HeaderAction(
              tooltip: l10n.notifTooltip,
              icon: Icons.settings_outlined,
              onPressed: () => context.push(RoutePaths.settings),
            ),
            const SizedBox(width: 12),
          ],
          title: Row(
            children: [
              const RemoteLogo(size: 32),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  ref.remoteText(context, 'app_name', Env.appName),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        body: Stack(
          key: _bodyKey,
          children: [
            SkeletonRefresh(
              onRefresh: () => _refresh(context, ref),
              skeleton: SkeletonList(
                count: 2,
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
                header: const ContentWidth(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Skeleton(
                            child: Bone(
                              widthFactor: 1,
                              height: 150,
                              radius: 24,
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        MarketSummarySkeleton(),
                      ],
                    ),
                  ),
                ),
                itemBuilder: (_, _) => const ContentWidth(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: IpoCardSkeleton(),
                  ),
                ),
              ),
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.depth == 0 &&
                      notification.metrics.axis == Axis.vertical) {
                    _checkPin();
                  }
                  return false;
                },
                child: ListView.separated(
                  // Always scrollable, so pull-to-refresh works on a short page.
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 4, bottom: 32),
                  itemCount: children.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 20),
                  itemBuilder: (context, index) => ContentWidth(
                    child: EntranceFade(index: index, child: children[index]),
                  ),
                ),
              ),
            ),
            // Once the board toggle scrolls away, a copy of it stays at the
            // top until the live list it filters has gone too.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AnimatedSwitcher(
                duration: Motion.reduced(context)
                    ? Duration.zero
                    : Motion.quick,
                // Slides down from under the app bar (the body clips it there). No
                // fade: an opacity over the toggle's blur is not something the
                // Impeller renderer can draw.
                transitionBuilder: (child, animation) => SlideTransition(
                  position: Tween(
                    begin: const Offset(0, -1.2),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
                child: _pinned
                    ? const ContentWidth(child: _PinnedToggle())
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    // The config and the IPO list together; the IPO list's failure is the
    // one worth reporting, since it is what the screen is mostly made of.
    final (config, ipos, _) = await (
      ref.read(appConfigProvider.notifier).refresh(),
      ref.read(ipoListProvider.notifier).refresh(),
      ref.read(newsProvider.notifier).refresh(),
    ).wait;
    final failed = ipos is Err ? ipos : config;
    if (failed case Err(:final failure)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }
}

/// The board toggle, pinned under the app bar on frosted glass.
class _PinnedToggle extends StatelessWidget {
  const _PinnedToggle();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, _HomePageState._pinnedTop, 16, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.4)
                  : const Color(0xFF0B3F53).withValues(alpha: 0.16),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: ColoredBox(
              color: theme.colorScheme.surface.withValues(
                alpha: isDark ? 0.5 : 0.6,
              ),
              child: const HomeBoardToggle(
                key: ValueKey('home-board-toggle-pinned'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StaleNotice extends StatelessWidget {
  const _StaleNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 18,
                color: scheme.onSecondaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(color: scheme.onSecondaryContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round, tinted button for the header.
class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Pressable(
      scale: 0.9,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: scheme.primary.withValues(alpha: 0.1),
          foregroundColor: scheme.primary,
        ),
        icon: Icon(icon),
      ),
    );
  }
}
