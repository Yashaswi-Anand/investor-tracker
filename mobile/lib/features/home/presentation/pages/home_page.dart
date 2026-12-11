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
import '../../../app_config/domain/entities/app_config.dart';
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
  static const String news = 'news';
  static const String quickLinks = 'quick_links';

  static const Set<String> drawable = {
    banners,
    marketSummary,
    liveIpos,
    news,
    quickLinks,
  };

  /// Used only when a config lists no sections at all.
  static const List<String> defaults = [
    banners,
    marketSummary,
    liveIpos,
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

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sections = ref.watch(visibleHomeSectionsProvider);
    final banners = ref.watch(activeBannersProvider);
    // The highest-GMP upcoming issues ride in the same carousel, after the
    // server's banners — the most subscribed ones while GMP is hidden.
    final today = ref.watch(istTodayProvider);
    final hideGmp = ref.watch(hideGmpCarouselProvider);
    final hot = [
      for (final ipo in ref.watch(hotIposProvider))
        hotIpoSlide(context, ipo, today, hideGmp: hideGmp),
    ];
    final stale =
        ref.watch(configSyncFailureProvider) != null &&
        ref.watch(configOrFallbackProvider.select((c) => c.origin)) !=
            ConfigOrigin.remote;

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
          HomeSectionIds.liveIpos => const LiveIposSection(),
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
        body: SkeletonRefresh(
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
                        child: Bone(widthFactor: 1, height: 150, radius: 24),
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
