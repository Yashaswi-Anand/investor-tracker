import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/failure_text.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import '../providers/ipo_providers.dart';
import 'ipo_card.dart';
import 'ipo_ui.dart';

/// Open now, upcoming, and the best GMP per board: the three things people
/// open the app to check.
class MarketSummarySection extends ConsumerWidget {
  const MarketSummarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(ipoListProvider.select((list) => list.hasValue));
    if (!loaded) return const SizedBox.shrink();
    final summary = ref.watch(marketSummaryProvider);

    void openList(IpoStatus status) {
      ref.read(ipoFilterProvider.notifier)
        ..reset()
        ..setStatus(status);
      context.go(RoutePaths.ipos);
    }

    final tops = [?summary.topMainboard, ?summary.topSme];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _CountTile(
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
          if (tops.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Text(
                      l10n.homeTopGmp,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  for (final ipo in tops)
                    ListTile(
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
                      trailing: GmpValue(ipo: ipo),
                      onTap: () => context.push(RoutePaths.ipoDetail(ipo.slug)),
                    ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({
    required this.label,
    required this.count,
    required this.caption,
    required this.onTap,
  });

  final String label;
  final int count;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  Fmt.number(count),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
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
    );
  }
}

/// The first few live and upcoming issues, with a way to the full list.
class LiveIposSection extends ConsumerWidget {
  const LiveIposSection({super.key, this.limit = 5});

  final int limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(ipoListProvider);
    if (!list.hasValue) {
      if (list.isLoading) {
        return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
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
    final ipos = ref.watch(sortedIposProvider).take(limit).toList();
    if (ipos.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
              TextButton(
                onPressed: () {
                  ref.read(ipoFilterProvider.notifier).reset();
                  context.go(RoutePaths.ipos);
                },
                child: Text(l10n.seeAll),
              ),
            ],
          ),
          for (final ipo in ipos) ...[
            IpoCard(ipo: ipo),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
