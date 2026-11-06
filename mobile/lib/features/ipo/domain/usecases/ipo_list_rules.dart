import '../../../../core/utils/calendar_date.dart';
import '../entities/ipo.dart';

/// The list's order, as on the website's dashboard (web/lib/data.js).
///
/// Live issues first, then upcoming, allotment, closed, listed. Within a
/// group, the nearest countdown first — closing tomorrow above closing next
/// week. Allotment and listed read newest-first by their own date, because
/// for those the interesting one is the one that just happened.
final class SortIpos {
  const SortIpos();

  static const Map<IpoStatus, int> _rank = {
    IpoStatus.open: 0,
    IpoStatus.upcoming: 1,
    IpoStatus.allotment: 2,
    IpoStatus.closed: 3,
    IpoStatus.listed: 4,
  };

  List<Ipo> call(Iterable<Ipo> ipos, CalendarDate today) =>
      [...ipos]..sort((a, b) => _compare(a, b, today));

  static int _compare(Ipo a, Ipo b, CalendarDate today) {
    final byStatus = (_rank[a.status] ?? 9).compareTo(_rank[b.status] ?? 9);
    if (byStatus != 0) return byStatus;

    final own = switch (a.status) {
      IpoStatus.allotment => (Ipo ipo) => ipo.allotmentDate,
      IpoStatus.listed => (Ipo ipo) => ipo.listingDate,
      _ => null,
    };
    if (own != null) {
      final aDate = own(a);
      final bDate = own(b);
      // A missing date sinks rather than sorting as the oldest possible.
      if (aDate != null && bDate == null) return -1;
      if (aDate == null && bDate != null) return 1;
      if (aDate != null && bDate != null && aDate != bDate) {
        return bDate.compareTo(aDate);
      }
    }

    final aDays = a.daysToMilestone(today);
    final bDays = b.daysToMilestone(today);
    if (aDays != null && bDays != null) {
      if (aDays != bDays) return aDays.compareTo(bDays);
    } else if (aDays != null) {
      return -1;
    } else if (bDays != null) {
      return 1;
    }

    final aOpen = a.openDate;
    final bOpen = b.openDate;
    if (aOpen != bOpen) {
      if (aOpen == null) return 1;
      if (bOpen == null) return -1;
      return bOpen.compareTo(aOpen);
    }
    return a.displayName.compareTo(b.displayName);
  }
}

enum BoardFilter { all, mainboard, sme }

enum IpoSort { live, gmp, gmpPercent, subscription }

/// What the reader has narrowed the list to.
final class IpoFilter {
  const IpoFilter({
    this.status,
    this.board = BoardFilter.all,
    this.query = '',
    this.sort = IpoSort.live,
  });

  /// Null is every status.
  final IpoStatus? status;
  final BoardFilter board;
  final String query;
  final IpoSort sort;

  bool get isDefault =>
      status == null &&
      board == BoardFilter.all &&
      query.trim().isEmpty &&
      sort == IpoSort.live;

  IpoFilter copyWith({
    IpoStatus? Function()? status,
    BoardFilter? board,
    String? query,
    IpoSort? sort,
  }) => IpoFilter(
    status: status == null ? this.status : status(),
    board: board ?? this.board,
    query: query ?? this.query,
    sort: sort ?? this.sort,
  );

  @override
  bool operator ==(Object other) =>
      other is IpoFilter &&
      other.status == status &&
      other.board == board &&
      other.query == query &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(status, board, query, sort);
}

/// The filtered list, plus the counts the filter chips show.
final class FilteredIpos {
  const FilteredIpos({
    required this.ipos,
    required this.statusCounts,
    required this.boardCounts,
  });

  final List<Ipo> ipos;

  /// Per status (null = all), within the chosen board — each row of chips
  /// reflects what the other has narrowed, as on the site.
  final Map<IpoStatus?, int> statusCounts;
  final Map<BoardFilter, int> boardCounts;
}

final class FilterIpos {
  const FilterIpos();

  /// [sorted] must already be in [SortIpos] order; the live sort keeps it.
  FilteredIpos call(List<Ipo> sorted, IpoFilter filter) {
    final searched = _search(sorted, filter.query);

    bool boardMatches(Ipo ipo) => switch (filter.board) {
      BoardFilter.all => true,
      BoardFilter.mainboard => ipo.board == IpoBoard.mainboard,
      BoardFilter.sme => ipo.board == IpoBoard.sme,
    };
    bool statusMatches(Ipo ipo) =>
        filter.status == null || ipo.status == filter.status;

    final byBoard = searched.where(boardMatches).toList();
    final byStatus = searched.where(statusMatches).toList();

    final statusCounts = <IpoStatus?, int>{null: byBoard.length};
    for (final ipo in byBoard) {
      statusCounts[ipo.status] = (statusCounts[ipo.status] ?? 0) + 1;
    }
    final boardCounts = <BoardFilter, int>{
      BoardFilter.all: byStatus.length,
      BoardFilter.mainboard: byStatus
          .where((ipo) => ipo.board == IpoBoard.mainboard)
          .length,
      BoardFilter.sme: byStatus
          .where((ipo) => ipo.board == IpoBoard.sme)
          .length,
    };

    final visible = byBoard.where(statusMatches).toList();
    return FilteredIpos(
      ipos: _sorted(visible, filter.sort),
      statusCounts: statusCounts,
      boardCounts: boardCounts,
    );
  }

  /// Every word must appear in the name, symbol, board, status or one of
  /// the figures. Numbers match unformatted: a reader types 1200, not 1,200.
  static List<Ipo> _search(List<Ipo> ipos, String query) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return ipos;
    return [
      for (final ipo in ipos)
        if (words.every(_haystack(ipo).contains)) ipo,
    ];
  }

  static String _haystack(Ipo ipo) {
    String? plain(num? value) => value == null
        ? null
        : (value == value.roundToDouble() ? '${value.round()}' : '$value');
    return [
      ipo.name,
      ipo.shortName,
      ipo.symbol,
      ipo.board.name,
      ipo.status.name,
      plain(ipo.lotSize),
      plain(ipo.priceBandLow),
      plain(ipo.priceBandHigh),
      plain(ipo.minInvestment),
      plain(ipo.gmp),
    ].whereType<String>().join(' ').toLowerCase();
  }

  /// A figure the issue does not have sorts last, whichever way.
  static List<Ipo> _sorted(List<Ipo> ipos, IpoSort sort) {
    double? key(Ipo ipo) => switch (sort) {
      IpoSort.live => null,
      IpoSort.gmp => ipo.gmp,
      IpoSort.gmpPercent => ipo.gmpPercent,
      IpoSort.subscription => ipo.subscriptionTotal,
    };
    if (sort == IpoSort.live) return ipos;
    final indexed = ipos.indexed.toList()
      ..sort((a, b) {
        final ka = key(a.$2);
        final kb = key(b.$2);
        if (ka == null && kb == null) return a.$1.compareTo(b.$1);
        if (ka == null) return 1;
        if (kb == null) return -1;
        final byValue = kb.compareTo(ka);
        // Stable: equal figures keep the live order.
        return byValue != 0 ? byValue : a.$1.compareTo(b.$1);
      });
    return [for (final (_, ipo) in indexed) ipo];
  }
}
