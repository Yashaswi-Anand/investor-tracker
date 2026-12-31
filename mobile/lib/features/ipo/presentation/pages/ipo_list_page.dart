import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result/result.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/arrow_scroller.dart';
import '../../../../core/widgets/failure_text.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../ads/ad_rules.dart';
import '../../../ads/ad_slot.dart';
import '../../../app_config/presentation/providers/display_providers.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/ipo_list_rules.dart';
import '../providers/ipo_providers.dart';
import '../widgets/ipo_card.dart';
import '../widgets/ipo_filter_sheet.dart';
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
  final FocusNode _searchFocus = FocusNode();

  /// Whether the title has given way to the search field. Search is an icon
  /// at the top right until it is tapped; a query already in force (the tab
  /// was left mid-search) opens it, so a filtered list never shows without
  /// the words that filtered it.
  late bool _searching;

  @override
  void initState() {
    super.initState();
    final query = ref.read(ipoFilterProvider).query;
    _search = TextEditingController(text: query);
    _searching = query.trim().isNotEmpty;
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searching = true);
    // After the field exists, so the keyboard comes up with it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  /// Closing is also clearing: a collapsed icon gives no sign that a query
  /// is still narrowing the list.
  void _closeSearch() {
    _search.clear();
    ref.read(ipoFilterProvider.notifier).setQuery('');
    _searchFocus.unfocus();
    setState(() => _searching = false);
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
        titleSpacing: _searching ? 8 : null,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [...previous, ?current],
          ),
          child: _searching
              ? TextField(
                  key: const ValueKey('ipo-search-field'),
                  controller: _search,
                  focusNode: _searchFocus,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    isDense: true,
                    border: InputBorder.none,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                  onChanged: ref.read(ipoFilterProvider.notifier).setQuery,
                  onSubmitted: (_) => _searchFocus.unfocus(),
                )
              : Align(
                  key: const ValueKey('ipo-title'),
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.iposTitle,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
        ),
        actions: [
          if (_searching)
            IconButton(
              key: const ValueKey('ipo-search-close'),
              tooltip: l10n.close,
              icon: const Icon(Icons.close_rounded),
              onPressed: _closeSearch,
            )
          else
            IconButton(
              key: const ValueKey('ipo-search-button'),
              tooltip: l10n.searchHint,
              icon: const Icon(Icons.search_rounded),
              onPressed: _openSearch,
            ),
          const SizedBox(width: 4),
        ],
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
    final hideGmp = ref.watch(hideGmpIpoListProvider);
    // As applied: a GMP sort hidden by the site owner shows as the live one.
    final filter = ref.watch(appliedIpoFilterProvider);
    final controller = ref.read(ipoFilterProvider.notifier);

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (fromCache)
          SliverToBoxAdapter(
            child: ContentWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                child: _Notice(text: l10n.offlineList(Fmt.stamp(savedAt))),
              ),
            ),
          ),
        // The status toggle stays pinned at the top while the
        // list scrolls under them. Sized by its content, so a larger font
        // setting grows it rather than clipping the toggle.
        PinnedHeaderSliver(
          child: _FrostWhenScrolled(
            child: ContentWidth(
              // Search lives in the app bar now, as an icon that opens a
              // field; only the status row is pinned here. Its own side
              // padding matches the news page's row, so the arrows line up
              // with the cards below.
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
                child: _StatusToggle(filter: filter),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Toolbar(filter: filter),
                  if (filter.activeCount > 0) ...[
                    const SizedBox(height: 10),
                    _ActiveFilters(filter: filter),
                  ],
                  if (filter.activeCount > 0 || filter.query.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        [
                          l10n.filterSummary(
                            filtered.ipos.length,
                            filtered.total,
                          ),
                          if (filter.period != IpoPeriod.all)
                            periodLabel(l10n, filter.period),
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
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
              // The list, then the ad slot (nothing at all while ads are off).
              itemCount: filtered.ipos.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => ContentWidth(
                child: index == filtered.ipos.length
                    ? const AdSlot(
                        placement: AdPlacement.ipoList,
                        clearance: 140,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          EntranceFade(
                            // Keyed by IPO, so a new filter replays the
                            // entrance.
                            key: ValueKey(filtered.ipos[index].slug),
                            index: index,
                            child: IpoCard(
                              ipo: filtered.ipos[index],
                              hideGmp: hideGmp,
                            ),
                          ),
                          if (adFollowsCard(index, filtered.ipos.length))
                            const AdSlot(
                              key: ValueKey('ipo-cards-ad'),
                              placement: AdPlacement.ipoCards,
                              margin: EdgeInsets.only(top: 12),
                            ),
                        ],
                      ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The pinned search and toggle's ground: clear at the top of the list,
/// frosted glass once cards start sliding under it.
class _FrostWhenScrolled extends StatefulWidget {
  const _FrostWhenScrolled({required this.child});

  final Widget child;

  @override
  State<_FrostWhenScrolled> createState() => _FrostWhenScrolledState();
}

class _FrostWhenScrolledState extends State<_FrostWhenScrolled> {
  ScrollPosition? _position;
  bool _frosted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _position) return;
    _position?.removeListener(_update);
    _position = position?..addListener(_update);
    _update();
  }

  void _update() {
    final position = _position;
    final frosted =
        position != null && position.hasPixels && position.pixels > 2;
    if (frosted != _frosted && mounted) setState(() => _frosted = frosted);
  }

  @override
  void dispose() {
    _position?.removeListener(_update);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(
        sigmaX: _frosted ? 18 : 0,
        sigmaY: _frosted ? 18 : 0,
      ),
      child: ColoredBox(
        color: _frosted
            ? Theme.of(context).colorScheme.surface.withValues(alpha: 0.35)
            : Colors.transparent,
        child: widget.child,
      ),
    ),
  );
}

/// The statuses the quick toggle offers; null is every status.
///
/// In the order an issue moves through them. Allotment sits between
/// upcoming and listed: the days when an applicant is waiting to learn
/// whether they got shares are when this list is opened most.
const _toggleStatuses = <IpoStatus?>[
  null,
  IpoStatus.open,
  IpoStatus.upcoming,
  IpoStatus.allotment,
  IpoStatus.listed,
];

/// "All | Open | Upcoming | Allotment | Listed" at the top: one tap to the
/// status people switch between most. It sets the same status filter the
/// sheet does, so the two always agree.
///
/// A row that scrolls sideways, like the companies on the news page, rather
/// than five equal slices of the screen: at phone width a fifth of the row
/// is narrower than the word "Allotment", and squeezing or shrinking the
/// labels to fit made the whole bar look wrong.
class _StatusToggle extends ConsumerWidget {
  const _StatusToggle({required this.filter});

  final IpoFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final statuses = filter.statuses;
    final selected = switch (statuses.length) {
      0 => 0,
      1 => _toggleStatuses.indexOf(statuses.single),
      _ => -1,
    };
    return Semantics(
      container: true,
      child: SizedBox(
        key: const ValueKey('ipo-status-toggle'),
        height: 48,
        // Arrows at the ends say the row scrolls, and move it.
        child: ArrowScroller(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              for (final (index, status) in _toggleStatuses.indexed) ...[
                if (index > 0) const SizedBox(width: 8),
                RevealWhenSelected(
                  selected: index == selected,
                  child: _StatusPill(
                    label: statusLabel(l10n, status),
                    selected: index == selected,
                    onTap: () =>
                        ref.read(ipoFilterProvider.notifier).setStatus(status),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One status in the row. Drawn like the news page's company pills, so the
/// two tabs read as one app: the chosen one fills with the brand gradient
/// and lifts, the rest sit quietly on the page.
class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = Motion.reduced(context) ? Duration.zero : Motion.medium;
    final accent = Color.lerp(scheme.primary, const Color(0xFF52B2D5), 0.55)!;

    return Center(
      child: Semantics(
        button: true,
        selected: selected,
        child: Pressable(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: onTap,
              child: AnimatedContainer(
                duration: duration,
                curve: Motion.enter,
                height: 40,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: selected
                      ? LinearGradient(colors: [scheme.primary, accent])
                      : null,
                  color: selected
                      ? null
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  border: Border.all(
                    color: selected
                        ? Colors.transparent
                        : scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: AnimatedDefaultTextStyle(
                  duration: duration,
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: selected ? Colors.white : scheme.onSurface,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                  child: Text(label, maxLines: 1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Filters" and the sort, side by side under the search, as on the
/// website's phone layout.
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.filter});

  final IpoFilter filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final active = filter.activeCount;
    return Row(
      children: [
        _PillButton(
          key: const ValueKey('ipo-filters-button'),
          icon: Icons.tune_rounded,
          label: l10n.filtersButton,
          semanticsLabel: active > 0
              ? '${l10n.filtersButton}, ${l10n.filtersActive(active)}'
              : l10n.filtersButton,
          highlighted: active > 0,
          trailing: active > 0 ? _CountBadge(count: active) : null,
          onTap: () => unawaited(showIpoFilterSheet(context)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PillButton(
            key: const ValueKey('ipo-sort-button'),
            icon: Icons.swap_vert_rounded,
            label: sortLabel(l10n, filter.sort),
            semanticsLabel:
                '${l10n.sortLabel}: ${sortLabel(l10n, filter.sort)}',
            highlighted: filter.sort != IpoSort.live,
            expand: true,
            trailing: const Icon(Icons.expand_more_rounded, size: 20),
            onTap: () => unawaited(showIpoSortSheet(context)),
          ),
        ),
      ],
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.icon,
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
    this.highlighted = false,
    this.expand = false,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String label;
  final String semanticsLabel;
  final VoidCallback onTap;
  final bool highlighted;
  final bool expand;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = highlighted ? scheme.primary : scheme.onSurface;
    final radius = BorderRadius.circular(24);
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: foreground,
      ),
    );
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Material(
        color: highlighted
            ? scheme.primary.withValues(alpha: 0.12)
            : scheme.surface.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: highlighted ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  Icon(icon, size: 19, color: foreground),
                  const SizedBox(width: 8),
                  if (expand) Expanded(child: text) else text,
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    IconTheme.merge(
                      data: IconThemeData(color: foreground),
                      child: trailing!,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        '$count',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// What the sheet has on, one chip each, so a filter can come off without
/// reopening the sheet.
class _ActiveFilters extends ConsumerWidget {
  const _ActiveFilters({required this.filter});

  final IpoFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(ipoFilterProvider.notifier);
    final chips = <(String, VoidCallback)>[
      if (filter.period != IpoPeriod.all)
        (periodLabel(l10n, filter.period), controller.clearPeriod),
      for (final status in filterStatuses)
        if (filter.statuses.contains(status))
          (statusLabel(l10n, status), () => controller.removeStatus(status)),
      for (final board in [IpoBoard.mainboard, IpoBoard.sme])
        if (filter.boards.contains(board))
          (boardLabel(l10n, board), () => controller.removeBoard(board)),
      if (filter.closingToday)
        (l10n.closingToday, controller.clearClosingToday),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (label, onRemove) in chips)
          InputChip(
            label: Text(label),
            onDeleted: onRemove,
            deleteButtonTooltipMessage: l10n.filterRemove(label),
            deleteIcon: const Icon(Icons.close_rounded, size: 16),
            shape: const StadiumBorder(),
            visualDensity: VisualDensity.compact,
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

/// The IPO tab while loading: search bar, filter and sort, then cards.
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
                  Bone(width: 112, height: 46, radius: 23),
                  SizedBox(width: 10),
                  Expanded(child: Bone(widthFactor: 1, height: 46, radius: 23)),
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
