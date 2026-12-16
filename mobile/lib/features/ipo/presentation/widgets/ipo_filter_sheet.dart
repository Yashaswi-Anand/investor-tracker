import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../app_config/presentation/providers/display_providers.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/ipo_list_rules.dart';
import '../providers/ipo_providers.dart';
import 'ipo_ui.dart';

/// The statuses in the order the website's filter sheet lists them.
const filterStatuses = [
  IpoStatus.open,
  IpoStatus.upcoming,
  IpoStatus.closed,
  IpoStatus.allotment,
  IpoStatus.listed,
];

String periodLabel(AppLocalizations l10n, IpoPeriod period) => switch (period) {
  IpoPeriod.all => l10n.periodAll,
  IpoPeriod.thisWeek => l10n.periodThisWeek,
  IpoPeriod.lastWeek => l10n.periodLastWeek,
  IpoPeriod.thisMonth => l10n.periodThisMonth,
  IpoPeriod.lastMonth => l10n.periodLastMonth,
};

String sortLabel(AppLocalizations l10n, IpoSort sort) => switch (sort) {
  IpoSort.live => l10n.sortLive,
  IpoSort.gmp => l10n.sortGmp,
  IpoSort.gmpPercent => l10n.sortGmpPercent,
  IpoSort.subscription => l10n.sortSubscription,
  IpoSort.closingSoon => l10n.sortClosingSoon,
  IpoSort.issueSize => l10n.sortIssueSize,
  IpoSort.minInvestment => l10n.sortMinInvestment,
  IpoSort.price => l10n.sortPrice,
  IpoSort.openDate => l10n.sortOpenDate,
  IpoSort.closeDate => l10n.sortCloseDate,
  IpoSort.allotmentDate => l10n.sortAllotmentDate,
  IpoSort.listingDate => l10n.sortListingDate,
  IpoSort.name => l10n.sortName,
};

/// Opens the filter sheet: period, status, board and timing, as on the
/// website's phone layout. Nothing changes until "Show N IPOs" is tapped.
Future<void> showIpoFilterSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  // Over the bottom navigation, as the website's sheet covers the page.
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => const IpoFilterSheet(),
);

/// Opens the sort choices, in the same style as the filter sheet. A pick
/// applies at once: there is only one answer, so nothing to confirm.
Future<void> showIpoSortSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  // Over the bottom navigation, as the website's sheet covers the page.
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => const _SortSheet(),
);

class IpoFilterSheet extends ConsumerStatefulWidget {
  const IpoFilterSheet({super.key});

  @override
  ConsumerState<IpoFilterSheet> createState() => _IpoFilterSheetState();
}

class _IpoFilterSheetState extends ConsumerState<IpoFilterSheet> {
  // A draft: the list behind the sheet stays as it was until "Show".
  late IpoFilter _draft = ref.read(ipoFilterProvider);

  void _toggleStatus(IpoStatus status) => setState(() {
    final next = {..._draft.statuses};
    if (!next.remove(status)) next.add(status);
    _draft = _draft.copyWith(statuses: next);
  });

  void _toggleBoard(IpoBoard board) => setState(() {
    final next = {..._draft.boards};
    if (!next.remove(board)) next.add(board);
    _draft = _draft.copyWith(boards: next);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Counted for the draft, so every number already says what tapping
    // "Show" would give.
    final counts = const FilterIpos()(
      ref.watch(sortedIposProvider),
      _draft,
      ref.watch(istTodayProvider),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHeader(title: l10n.filtersButton),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                _Section(title: l10n.filterPeriod),
                for (final period in IpoPeriod.values)
                  _OptionTile(
                    key: ValueKey('filter-period-${period.name}'),
                    label: periodLabel(l10n, period),
                    selected: _draft.period == period,
                    multi: false,
                    onTap: () => setState(
                      () => _draft = _draft.copyWith(period: period),
                    ),
                  ),
                _Section(title: l10n.filterStatus, hint: l10n.filterPickMany),
                for (final status in filterStatuses)
                  _OptionTile(
                    key: ValueKey('filter-status-${status.name}'),
                    label: statusLabel(l10n, status),
                    count: counts.statusCounts[status] ?? 0,
                    selected: _draft.statuses.contains(status),
                    multi: true,
                    onTap: () => _toggleStatus(status),
                  ),
                _Section(title: l10n.filterBoard),
                for (final board in [IpoBoard.mainboard, IpoBoard.sme])
                  _OptionTile(
                    key: ValueKey('filter-board-${board.name}'),
                    label: boardLabel(l10n, board),
                    count: counts.boardCounts[board] ?? 0,
                    selected: _draft.boards.contains(board),
                    multi: true,
                    onTap: () => _toggleBoard(board),
                  ),
                _Section(title: l10n.filterTiming),
                _OptionTile(
                  key: const ValueKey('filter-closing-today'),
                  label: l10n.closingToday,
                  count: counts.closingTodayCount,
                  selected: _draft.closingToday,
                  multi: true,
                  onTap: () => setState(
                    () => _draft = _draft.copyWith(
                      closingToday: !_draft.closingToday,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _SheetFooter(
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(96, 52),
                  shape: const StadiumBorder(),
                  textStyle: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: _draft.activeCount == 0
                    ? null
                    : () => setState(() => _draft = _draft.sheetCleared),
                child: Text(l10n.filterReset),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _GradientButton(
                  key: const ValueKey('filter-show'),
                  label: l10n.filterShow(counts.ipos.length),
                  onPressed: () {
                    ref.read(ipoFilterProvider.notifier).applySheet(_draft);
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SortSheet extends ConsumerWidget {
  const _SortSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(appliedIpoFilterProvider.select((f) => f.sort));
    final hideGmp = ref.watch(hideGmpIpoListProvider);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHeader(title: l10n.sortLabel),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                for (final sort in IpoSort.values)
                  if (!(hideGmp && sort.usesGmp))
                    _OptionTile(
                      key: ValueKey('sort-${sort.name}'),
                      label: sortLabel(l10n, sort),
                      selected: sort == current,
                      multi: false,
                      onTap: () {
                        ref.read(ipoFilterProvider.notifier).setSort(sort);
                        Navigator.of(context).pop();
                      },
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton.filledTonal(
            tooltip: AppLocalizations.of(context).filtersClose,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _SheetFooter extends StatelessWidget {
  const _SheetFooter({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Row(children: children),
      ),
    );
  }
}

/// A group heading in the sheet: small caps, with an optional hint.
class _Section extends StatelessWidget {
  const _Section({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: muted,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(
              hint!,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// One choice in the sheet: a full-width row with a radio (one of a group)
/// or a checkbox (any of a group), and a count on the right.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.multi,
    required this.onTap,
    this.count,
    super.key,
  });

  final String label;
  final bool selected;
  final bool multi;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(16);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: selected,
        checked: multi ? selected : null,
        inMutuallyExclusiveGroup: !multi,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                color: selected
                    ? scheme.primary.withValues(alpha: 0.12)
                    : scheme.surfaceContainerHigh,
                borderRadius: radius,
                border: Border.all(
                  color: selected ? scheme.primary : Colors.transparent,
                  width: 1.4,
                ),
              ),
              child: Row(
                children: [
                  _Indicator(selected: selected, multi: multi),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: selected ? scheme.primary : scheme.onSurface,
                      ),
                    ),
                  ),
                  if (count != null)
                    Text(
                      '$count',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.selected, required this.multi});

  final bool selected;
  final bool multi;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ring = selected ? scheme.primary : scheme.outline;
    if (multi) {
      return AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: ring, width: 2),
        ),
        child: selected
            ? Icon(Icons.check_rounded, size: 16, color: scheme.onPrimary)
            : null,
      );
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 2),
      ),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 160),
        scale: selected ? 1 : 0,
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.primary,
          ),
        ),
      ),
    );
  }
}

final _deepTeal = BrandColors.heroGround.reversed.toList();

/// The sheet's main action, on the brand gradient like the website's.
class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(26);
    return Semantics(
      button: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          // The logo's deep teal in both themes: white text stays readable
          // on it, where the dark theme's brighter accent would not.
          gradient: LinearGradient(colors: _deepTeal),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: SizedBox(
              height: 52,
              child: Center(
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
