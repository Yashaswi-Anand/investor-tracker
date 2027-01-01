import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/failure_text.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/see_more_button.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../ads/ad_rules.dart';
import '../../../ads/ad_slot.dart';
import '../../../app_config/presentation/providers/display_providers.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/ipo_list_rules.dart';
import '../providers/ipo_providers.dart';
import 'ipo_card.dart';
import 'ipo_ui.dart';

/// Open now, upcoming, and the best GMP per board: the three things people
/// open the app to check. While the site owner has GMP hidden, the most
/// subscribed open issue per board takes the GMP card's place; the card is
/// left out while nothing is open.
class MarketSummarySection extends ConsumerWidget {
  const MarketSummarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(ipoListProvider.select((list) => list.hasValue));
    final loading = ref.watch(ipoListProvider.select((list) => list.isLoading));
    if (!loaded) {
      return loading ? const MarketSummarySkeleton() : const SizedBox.shrink();
    }
    final summary = ref.watch(marketSummaryProvider);
    final hideGmp = ref.watch(hideGmpHomeProvider);

    void openList(IpoStatus status) {
      ref.read(ipoFilterProvider.notifier)
        ..reset()
        ..setStatus(status);
      context.go(RoutePaths.ipos);
    }

    // Highest first, so the 1 badge goes to the bigger figure.
    final tops = hideGmp ? summary.subscriptionLeaders : summary.gmpLeaders;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // As tall as the taller one: a caption may take one line or two.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _CountTile(
                    icon: Icons.bolt_rounded,
                    tint: MarketColors.of(context).up,
                    label: l10n.homeOpenNow,
                    count: summary.open.length,
                    caption: summary.open.isEmpty
                        ? l10n.homeNoneOpen
                        : summary.open
                              .take(2)
                              .map((ipo) => ipo.displayName)
                              .join(' · '),
                    onTap: () => openList(IpoStatus.open),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CountTile(
                    icon: Icons.event_available_rounded,
                    tint: Theme.of(context).colorScheme.primary,
                    label: l10n.homeUpcoming,
                    count: summary.upcoming.length,
                    caption: summary.upcoming.isEmpty
                        ? l10n.homeNoneUpcoming
                        : l10n.homeNext(summary.upcoming.first.displayName),
                    onTap: () => openList(IpoStatus.upcoming),
                  ),
                ),
              ],
            ),
          ),
          if (tops.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Row(
                      children: [
                        Icon(
                          hideGmp
                              ? Icons.groups_rounded
                              : Icons.local_fire_department_rounded,
                          size: 20,
                          color: MarketColors.of(context).warn,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          hideGmp ? l10n.homeTopSubscribed : l10n.homeTopGmp,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  for (final (rank, ipo) in tops.indexed)
                    ListTile(
                      leading: _RankBadge(rank: rank + 1),
                      title: Text(
                        ipo.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${boardLabel(l10n, ipo.board)} · '
                        '${statusLabel(l10n, ipo.status)}',
                      ),
                      trailing: hideGmp
                          ? SubscriptionValue(ipo: ipo)
                          : GmpValue(ipo: ipo),
                      onTap: () => context.push(RoutePaths.ipoDetail(ipo.slug)),
                    ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ],
          const UpcomingAllotmentCard(),
        ],
      ),
    );
  }
}

/// Issues that have closed for bidding and are waiting for allotment, with
/// the day it is due. Nothing at all while no issue is waiting.
class UpcomingAllotmentCard extends ConsumerStatefulWidget {
  const UpcomingAllotmentCard({super.key});

  /// Rows shown until the arrow is tapped.
  static const int collapsed = 2;

  @override
  ConsumerState<UpcomingAllotmentCard> createState() =>
      _UpcomingAllotmentCardState();
}

class _UpcomingAllotmentCardState extends ConsumerState<UpcomingAllotmentCard> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final ipos = ref.watch(upcomingAllotmentsProvider);
    if (ipos.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final market = MarketColors.of(context);
    final today = ref.watch(istTodayProvider);
    final muted = theme.colorScheme.onSurfaceVariant;
    final hidden = ipos.length - UpcomingAllotmentCard.collapsed;
    final shown = _all ? ipos : ipos.take(UpcomingAllotmentCard.collapsed);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                children: [
                  Icon(Icons.event_note_rounded, size: 20, color: market.warn),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.homeAllotment,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            MotionSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final ipo in shown)
                    ListTile(
                      key: ValueKey('allotment-${ipo.slug}'),
                      title: Text(
                        ipo.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        [
                          boardLabel(l10n, ipo.board),
                          if (ipo.closeDate != null)
                            '${l10n.statusClosed} ${Fmt.date(ipo.closeDate)}',
                        ].join(' · '),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Fmt.weekday(ipo.allotmentDate),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            switch (today.daysUntil(ipo.allotmentDate!)) {
                              0 => l10n.allotToday,
                              1 => l10n.allotTomorrow,
                              final days => l10n.allotInDays(days),
                            },
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: ipo.allotmentDate == today
                                  ? market.up
                                  : muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      onTap: () => context.push(RoutePaths.ipoDetail(ipo.slug)),
                    ),
                ],
              ),
            ),
            if (hidden > 0)
              _ExpandRow(
                hidden: hidden,
                expanded: _all,
                onTap: () => setState(() => _all = !_all),
              )
            else
              const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

/// The foot of a shortened list: "See more" and how many on the left, a
/// down arrow at the right edge that turns over once the list is open.
class _ExpandRow extends StatelessWidget {
  const _ExpandRow({
    required this.hidden,
    required this.expanded,
    required this.onTap,
  });

  final int hidden;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = expanded ? l10n.seeLess : l10n.seeMore;
    return Semantics(
      button: true,
      expanded: expanded,
      label: expanded ? label : '$label, +$hidden',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: scheme.primary.withValues(alpha: 0.07),
        child: InkWell(
          key: const ValueKey('allotment-expand'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                // Takes all the width the arrow leaves, so the arrow is at
                // the edge. A Spacer would share it with the label instead.
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!expanded) ...[
                        const SizedBox(width: 8),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            child: Text(
                              '+$hidden',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 28,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({
    required this.icon,
    required this.tint,
    required this.label,
    required this.count,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final int count;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Pressable(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tint.withValues(alpha: isDark ? 0.24 : 0.16),
                theme.colorScheme.surface.withValues(alpha: 0.2),
              ],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: tint.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(icon, size: 16, color: tint),
                          ),
                        ),
                      ],
                    ),
                    CountUpText(
                      value: count,
                      format: Fmt.number,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: tint,
                      ),
                    ),
                    Text(
                      caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The two count tiles and the top-GMP (or top-subscribed) card, while the
/// list loads. Both cards have the same shape, so one skeleton serves.
class MarketSummarySkeleton extends StatelessWidget {
  const MarketSummarySkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 16),
    child: LoadingSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _CountSkeleton()),
              SizedBox(width: 12),
              Expanded(child: _CountSkeleton()),
            ],
          ),
          SizedBox(height: 12),
          BoneCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone(width: 90, height: 14),
                SizedBox(height: 16),
                _RankRowBones(),
                SizedBox(height: 16),
                _RankRowBones(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _CountSkeleton extends StatelessWidget {
  const _CountSkeleton();

  @override
  Widget build(BuildContext context) => const BoneCard(
    padding: EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Bone(widthFactor: 0.6, height: 11)),
            Bone.circle(28),
          ],
        ),
        SizedBox(height: 10),
        Bone(width: 36, height: 28),
        SizedBox(height: 10),
        Bone(widthFactor: 0.9, height: 10),
      ],
    ),
  );
}

class _RankRowBones extends StatelessWidget {
  const _RankRowBones();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Bone.circle(32),
      SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Bone(widthFactor: 0.7, height: 14),
            SizedBox(height: 8),
            Bone(widthFactor: 0.4, height: 10),
          ],
        ),
      ),
      SizedBox(width: 14),
      Bone(width: 60, height: 16),
    ],
  );
}

/// 1, 2 in a small gradient coin, for the top-GMP or top-subscribed list.
class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: BrandColors.gradient(scheme),
        ),
      ),
      child: Text(
        '$rank',
        style: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// The boards the home toggle offers; null is every board.
const _homeBoards = <IpoBoard?>[null, IpoBoard.mainboard, IpoBoard.sme];

/// The board the home screen's live list is showing; null is every board.
/// Shared, so the toggle in the list and its pinned copy at the top of the
/// screen are always the same switch.
final homeBoardProvider = NotifierProvider<HomeBoard, IpoBoard?>(HomeBoard.new);

final class HomeBoard extends Notifier<IpoBoard?> {
  @override
  IpoBoard? build() => null;

  void select(IpoBoard? board) => state = board;
}

/// All / Mainboard / SME, for the home screen's live list.
class HomeBoardToggle extends ConsumerWidget {
  const HomeBoardToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(homeBoardProvider);
    return ToggleTabs(
      itemPadding: 13,
      labels: [
        l10n.filterAll,
        for (final board in _homeBoards.skip(1)) boardLabel(l10n, board!),
      ],
      selected: _homeBoards.indexOf(board),
      onSelected: (index) =>
          ref.read(homeBoardProvider.notifier).select(_homeBoards[index]),
    );
  }
}

/// The first few live and upcoming issues, with a way to the full list.
class LiveIposSection extends ConsumerWidget {
  const LiveIposSection({super.key, this.limit = 10, this.toggleKey});

  final int limit;

  /// Lets the home screen find the toggle, to pin a copy of it at the top
  /// once it scrolls away.
  final Key? toggleKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(homeBoardProvider);
    final list = ref.watch(ipoListProvider);
    if (!list.hasValue) {
      if (list.isLoading) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: LoadingSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Skeleton(child: Bone(width: 170, height: 18)),
                ),
                SizedBox(height: 16),
                IpoCardSkeleton(),
                SizedBox(height: 12),
                IpoCardSkeleton(),
              ],
            ),
          ),
        );
      }
      // Failed with nothing saved: say so, and offer the way out, rather
      // than leaving a gap where the main content of the screen should be.
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.cloud_off_rounded),
                const SizedBox(width: 12),
                Expanded(child: Text(failureText(l10n, list.error))),
                TextButton(
                  onPressed: () =>
                      unawaited(ref.read(ipoListProvider.notifier).refresh()),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      );
    }
    // Live first, as the list sorts; when nothing is live, the most recent
    // allotments and listings, which is what people check next.
    final sorted = ref.watch(sortedIposProvider);
    if (sorted.isEmpty) return const SizedBox.shrink();
    final ipos = sorted
        .where((ipo) => board == null || ipo.board == board)
        .take(limit)
        .toList();
    final hideGmp = ref.watch(hideGmpHomeProvider);

    void openAll() {
      ref.read(ipoFilterProvider.notifier)
        ..reset()
        ..applySheet(IpoFilter(boards: {?board}));
      context.go(RoutePaths.ipos);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AdSlot(
            key: ValueKey('home-top-ad'),
            placement: AdPlacement.homeTop,
            margin: EdgeInsets.only(bottom: 20),
          ),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.homeLiveTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              TextButton(onPressed: openAll, child: Text(l10n.seeAll)),
            ],
          ),
          const SizedBox(height: 4),
          KeyedSubtree(
            key: toggleKey,
            child: const HomeBoardToggle(key: ValueKey('home-board-toggle')),
          ),
          const SizedBox(height: 14),
          if (ipos.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.noMatches,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final (index, ipo) in ipos.indexed) ...[
            EntranceFade(
              // Keyed by IPO, so switching board replays the entrance.
              key: ValueKey(ipo.slug),
              index: index,
              child: IpoCard(ipo: ipo, hideGmp: hideGmp),
            ),
            const SizedBox(height: 12),
            // Once, and only with more cards below it.
            if (index + 1 == homeCardsBeforeAd &&
                ipos.length > homeCardsBeforeAd)
              const AdSlot(
                key: ValueKey('home-list-ad'),
                placement: AdPlacement.homeList,
                margin: EdgeInsets.only(bottom: 12),
              ),
          ],
          if (ipos.isNotEmpty) ...[
            const SizedBox(height: 4),
            SeeMoreButton(onPressed: openAll),
          ],
        ],
      ),
    );
  }
}

/// The latest listings and how each one opened, side by side: one card and
/// the edge of the next, so it is plain that the row slides. Nothing while
/// the list loads or has no listing price.
class RecentlyListedSection extends ConsumerWidget {
  const RecentlyListedSection({super.key});

  static const double _gap = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ipos = ref.watch(recentlyListedProvider);
    if (ipos.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);

    void openAll() {
      ref.read(ipoFilterProvider.notifier)
        ..reset()
        ..setStatus(IpoStatus.listed);
      context.go(RoutePaths.ipos);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.homeListedTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              TextButton(onPressed: openAll, child: Text(l10n.seeAll)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, box) {
            final room = box.maxWidth - 32;
            final width = ipos.length == 1
                ? room
                : (room * 0.92).clamp(0.0, 380.0);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, ipo) in ipos.indexed) ...[
                    if (index > 0) const SizedBox(width: _gap),
                    SizedBox(
                      key: ValueKey(ipo.slug),
                      width: width,
                      child: ListedIpoCard(ipo: ipo),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
