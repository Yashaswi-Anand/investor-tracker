import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result/result.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/failure_text.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/ipo_list_rules.dart';
import '../providers/ipo_providers.dart';
import '../widgets/ipo_card.dart';
import '../widgets/ipo_ui.dart';

/// Every IPO, filterable by status and board, searchable, sortable.
class IpoListPage extends ConsumerStatefulWidget {
  const IpoListPage({super.key});

  @override
  ConsumerState<IpoListPage> createState() => _IpoListPageState();
}

class _IpoListPageState extends ConsumerState<IpoListPage> {
  // Created in initState, not lazily: a page that only ever showed its
  // error state would otherwise first touch it in dispose, via a ref that
  // is already gone.
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: ref.read(ipoFilterProvider).query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final result = await ref.read(ipoListProvider.notifier).refresh();
    if (result case Err(:final failure)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(ipoListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.iposTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: const [_SortButton()],
      ),
      body: switch (list) {
        AsyncValue(:final value?) => SkeletonRefresh(
          onRefresh: _refresh,
          skeleton: const IpoListSkeleton(),
          child: _ListBody(
            search: _search,
            fromCache: value.fromCache,
            savedAt: value.fetchedAt,
          ),
        ),
        AsyncError(:final error) => MessageView(
          icon: Icons.cloud_off_rounded,
          title: l10n.iposTitle,
          message: failureText(l10n, error),
          actionLabel: l10n.retry,
          onAction: () => unawaited(_refresh()),
        ),
        _ => const IpoListSkeleton(),
      },
    );
  }
}

class _ListBody extends ConsumerStatefulWidget {
  const _ListBody({
    required this.search,
    required this.fromCache,
    required this.savedAt,
  });

  final TextEditingController search;
  final bool fromCache;
  final DateTime savedAt;

  /// How long the cards give way to skeletons: when the tab first opens
  /// (the list is usually already loaded from Home, so it would otherwise
  /// never show) and after a filter, sort or search change. Typing restarts
  /// it, so results land once typing pauses.
  static const Duration settle = Duration(milliseconds: 750);

  @override
  ConsumerState<_ListBody> createState() => _ListBodyState();
}

class _ListBodyState extends ConsumerState<_ListBody> {
  Timer? _settle;

  @override
  void initState() {
    super.initState();
    _settling = true;
    _settle = Timer(_ListBody.settle, () {
      if (mounted) setState(() => _settling = false);
    });
  }

  @override
  void dispose() {
    _settle?.cancel();
    super.dispose();
  }

  void _filterChanged(IpoFilter? previous, IpoFilter next) {
    if (previous == null || previous == next) return;
    _settle?.cancel();
    if (!_settling) setState(() => _settling = true);
    _settle = Timer(_ListBody.settle, () {
      if (mounted) setState(() => _settling = false);
    });
  }

  bool _settling = false;

  @override
  Widget build(BuildContext context) {
    final search = widget.search;
    final fromCache = widget.fromCache;
    final savedAt = widget.savedAt;
    ref.listen(ipoFilterProvider, _filterChanged);
    final l10n = AppLocalizations.of(context);
    final filtered = ref.watch(filteredIposProvider);
    final filter = ref.watch(ipoFilterProvider);
    final controller = ref.read(ipoFilterProvider.notifier);

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (fromCache) ...[
                    _Notice(text: l10n.offlineList(Fmt.stamp(savedAt))),
                    const SizedBox(height: 10),
                  ],
                  SearchBar(
                    controller: search,
                    hintText: l10n.searchHint,
                    leading: const Icon(Icons.search_rounded),
                    elevation: const WidgetStatePropertyAll(0),
                    trailing: [
                      if (filter.query.isNotEmpty)
                        IconButton(
                          tooltip: l10n.clearFilters,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            search.clear();
                            controller.setQuery('');
                          },
                        ),
                    ],
                    onChanged: controller.setQuery,
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _ChipRow(
            children: [
              for (final status in <IpoStatus?>[
                null,
                IpoStatus.open,
                IpoStatus.upcoming,
                IpoStatus.allotment,
                IpoStatus.closed,
                IpoStatus.listed,
              ])
                ChoiceChip(
                  label: Text(
                    '${statusLabel(l10n, status)} '
                    '${filtered.statusCounts[status] ?? 0}',
                  ),
                  selected: filter.status == status,
                  onSelected: (_) => controller.setStatus(status),
                ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: _ChipRow(
            children: [
              for (final board in BoardFilter.values)
                ChoiceChip(
                  label: Text(
                    '${switch (board) {
                      BoardFilter.all => l10n.boardAll,
                      BoardFilter.mainboard => l10n.boardMainboard,
                      BoardFilter.sme => l10n.boardSme,
                    }} ${filtered.boardCounts[board] ?? 0}',
                  ),
                  selected: filter.board == board,
                  onSelected: (_) => controller.setBoard(board),
                ),
            ],
          ),
        ),
        if (_settling)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverList.separated(
              itemCount: 3,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, _) =>
                  const ContentWidth(child: IpoCardSkeleton()),
            ),
          )
        else if (filtered.ipos.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: MessageView(
              icon: Icons.search_off_rounded,
              title: filter.isDefault ? l10n.emptyList : l10n.noMatches,
              message: '',
              actionLabel: filter.isDefault ? null : l10n.clearFilters,
              onAction: filter.isDefault
                  ? null
                  : () {
                      search.clear();
                      controller.reset();
                    },
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverList.separated(
              itemCount: filtered.ipos.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => ContentWidth(
                child: EntranceFade(
                  // Keyed by IPO, so a new filter replays the entrance.
                  key: ValueKey(filtered.ipos[index].slug),
                  index: index,
                  child: IpoCard(ipo: filtered.ipos[index]),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, index) => Center(child: children[index]),
    ),
  );
}

class _SortButton extends ConsumerWidget {
  const _SortButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(ipoFilterProvider.select((f) => f.sort));
    return PopupMenuButton<IpoSort>(
      tooltip: l10n.sortLabel,
      icon: const Icon(Icons.sort_rounded),
      initialValue: current,
      onSelected: ref.read(ipoFilterProvider.notifier).setSort,
      itemBuilder: (context) => [
        for (final sort in IpoSort.values)
          CheckedPopupMenuItem(
            value: sort,
            checked: sort == current,
            child: Text(switch (sort) {
              IpoSort.live => l10n.sortLive,
              IpoSort.gmp => l10n.sortGmp,
              IpoSort.gmpPercent => l10n.sortGmpPercent,
              IpoSort.subscription => l10n.sortSubscription,
            }),
          ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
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
    );
  }
}

/// The IPO tab while loading: search bar, filter chips, then cards.
class IpoListSkeleton extends StatelessWidget {
  const IpoListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SkeletonList(
    count: 4,
    header: const ContentWidth(
      child: Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Skeleton(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bone(widthFactor: 1, height: 52, radius: 26),
              SizedBox(height: 14),
              Row(
                children: [
                  Bone(width: 76, height: 34, radius: 10),
                  SizedBox(width: 8),
                  Bone(width: 70, height: 34, radius: 10),
                  SizedBox(width: 8),
                  Bone(width: 96, height: 34, radius: 10),
                ],
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Bone(width: 110, height: 34, radius: 10),
                  SizedBox(width: 8),
                  Bone(width: 104, height: 34, radius: 10),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    itemBuilder: (_, _) => const ContentWidth(child: IpoCardSkeleton()),
  );
}
