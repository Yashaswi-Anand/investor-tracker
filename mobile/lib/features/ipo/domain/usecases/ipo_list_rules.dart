import 'dart:math';

import '../../../../core/constants/features.dart';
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

/// The upcoming issues the grey market rates highest, for Home's carousel.
///
/// Ranked by GMP as a share of the price, since ₹40 on a ₹1,000 share is a
/// smaller premium than ₹20 on a ₹100 one. Only a positive GMP counts: a
/// slide saying "hot" about an issue trading at a discount would mislead.
/// When fewer than [minimum] upcoming issues qualify, open ones top it up,
/// so the carousel is not a lone card between IPO seasons.
final class HotIpos {
  const HotIpos({this.limit = 4, this.minimum = 3});

  final int limit;
  final int minimum;

  List<Ipo> call(Iterable<Ipo> ipos) {
    List<Ipo> rated(IpoStatus status) => [
      for (final ipo in ipos)
        if (ipo.status == status && (ipo.gmp ?? 0) > 0) ipo,
    ]..sort(_byPremium);
    final picks = rated(IpoStatus.upcoming);
    if (picks.length < minimum) picks.addAll(rated(IpoStatus.open));
    return picks.take(limit).toList();
  }

  static int _byPremium(Ipo a, Ipo b) {
    final pa = a.gmpPercent;
    final pb = b.gmpPercent;
    if (pa != null && pb != null && pa != pb) return pb.compareTo(pa);
    if (pa != null && pb == null) return -1;
    if (pa == null && pb != null) return 1;
    final byGmp = (b.gmp ?? 0).compareTo(a.gmp ?? 0);
    return byGmp != 0 ? byGmp : a.displayName.compareTo(b.displayName);
  }
}

/// The most subscribed open issues, for Home's "Top subscribed" card.
///
/// Open ones only: bidding on an upcoming issue has not started, and a
/// closed or allotted one can no longer be applied for. Only a positive
/// figure counts: an issue with no bids yet says nothing.
final class HighRatedIpos {
  const HighRatedIpos({this.limit = 4});

  final int limit;

  List<Ipo> call(Iterable<Ipo> ipos) {
    final rated = [
      for (final ipo in ipos)
        if (ipo.status == IpoStatus.open && (ipo.subscriptionTotal ?? 0) > 0)
          ipo,
    ]..sort(_bySubscription);
    return rated.take(limit).toList();
  }

  static int _bySubscription(Ipo a, Ipo b) {
    final byTotal = b.subscriptionTotal!.compareTo(a.subscriptionTotal!);
    return byTotal != 0 ? byTotal : a.displayName.compareTo(b.displayName);
  }
}

/// Issues whose bidding is over and whose allotment is still to come, for
/// Home's "Upcoming allotment" card: the soonest first.
///
/// Today counts as still to come. Only a date is published, never an hour,
/// so nothing says during the day whether the result is out. The scraper
/// moves an issue to [IpoStatus.allotment] as that day begins, which is why
/// both statuses are read and the date decides. An issue with no allotment
/// date is left out rather than guessed at.
final class UpcomingAllotments {
  const UpcomingAllotments();

  List<Ipo> call(Iterable<Ipo> ipos, CalendarDate today) => [
    for (final ipo in ipos)
      if (ipo.status == IpoStatus.closed || ipo.status == IpoStatus.allotment)
        if (ipo.allotmentDate case final date? when !date.isBefore(today)) ipo,
  ]..sort(_byDate);

  static int _byDate(Ipo a, Ipo b) {
    final byDate = a.allotmentDate!.compareTo(b.allotmentDate!);
    return byDate != 0 ? byDate : a.displayName.compareTo(b.displayName);
  }
}

/// The newest listings with their result, for Home: the latest listing day
/// first. One whose opening price is not known yet is left out, since the
/// card is about that price; it joins once the exchange publishes it.
final class RecentlyListed {
  const RecentlyListed({this.limit = 10});

  final int limit;

  List<Ipo> call(Iterable<Ipo> ipos) {
    final listed = [
      for (final ipo in ipos)
        if (ipo.status == IpoStatus.listed &&
            ipo.listingDate != null &&
            ipo.listingPrice != null)
          ipo,
    ]..sort(_newestFirst);
    return listed.take(limit).toList();
  }

  static int _newestFirst(Ipo a, Ipo b) {
    final byDate = b.listingDate!.compareTo(a.listingDate!);
    return byDate != 0 ? byDate : a.displayName.compareTo(b.displayName);
  }
}

/// The issues a reader can still apply for, for Home's carousel while GMP is
/// hidden (see `hideGmpCarouselProvider`): open and upcoming ones, never a
/// closed, allotment or listed one.
///
/// Open issues lead, the most subscribed first; one with no figure yet sinks
/// below those that have one. Upcoming issues follow, soonest first. When
/// many are open, [upcomingSlots] places are still kept for upcoming ones.
final class CarouselIpos {
  const CarouselIpos({this.limit = 6, this.upcomingSlots = 2});

  final int limit;
  final int upcomingSlots;

  List<Ipo> call(Iterable<Ipo> ipos) {
    final open = [
      for (final ipo in ipos)
        if (ipo.status == IpoStatus.open) ipo,
    ]..sort(_bySubscription);
    final upcoming = [
      for (final ipo in ipos)
        if (ipo.status == IpoStatus.upcoming) ipo,
    ]..sort(_byOpenDate);
    final kept = min(upcoming.length, upcomingSlots);
    final picks = open.take(limit - kept).toList();
    return picks..addAll(upcoming.take(limit - picks.length));
  }

  static int _bySubscription(Ipo a, Ipo b) {
    final byTotal = (b.subscriptionTotal ?? -1).compareTo(
      a.subscriptionTotal ?? -1,
    );
    return byTotal != 0 ? byTotal : a.displayName.compareTo(b.displayName);
  }

  static int _byOpenDate(Ipo a, Ipo b) {
    final aOpen = a.openDate;
    final bOpen = b.openDate;
    if (aOpen != bOpen) {
      if (aOpen == null) return 1;
      if (bOpen == null) return -1;
      return aOpen.compareTo(bOpen);
    }
    return a.displayName.compareTo(b.displayName);
  }
}

/// A window of days, as on the website's period filter (web/lib/format.js).
///
/// An IPO is in the window when any of its open, close or listing dates
/// falls inside it: one that opens in August and lists in September belongs
/// to both months. An IPO with no dates at all is never hidden — it has not
/// said when it happens.
enum IpoPeriod {
  all,
  thisWeek,
  lastWeek,
  thisMonth,
  lastMonth;

  /// First and last day, or null for [all]. Weeks start on Monday.
  ({CalendarDate from, CalendarDate to})? range(CalendarDate today) {
    switch (this) {
      case IpoPeriod.all:
        return null;
      case IpoPeriod.thisWeek:
      case IpoPeriod.lastWeek:
        final weekday = DateTime.utc(
          today.year,
          today.month,
          today.day,
        ).weekday;
        final monday = today.addDays(
          -(weekday - 1) - (this == IpoPeriod.lastWeek ? 7 : 0),
        );
        return (from: monday, to: monday.addDays(6));
      case IpoPeriod.thisMonth:
      case IpoPeriod.lastMonth:
        final offset = this == IpoPeriod.lastMonth ? -1 : 0;
        // DateTime normalises month 0 and day 0, leap years and all.
        final first = DateTime.utc(today.year, today.month + offset);
        final last = DateTime.utc(today.year, today.month + offset + 1, 0);
        return (
          from: CalendarDate(first.year, first.month, first.day),
          to: CalendarDate(last.year, last.month, last.day),
        );
    }
  }

  bool contains(Ipo ipo, CalendarDate today) {
    final window = range(today);
    if (window == null) return true;
    final dates = [?ipo.openDate, ?ipo.closeDate, ?ipo.listingDate];
    if (dates.isEmpty) return true;
    return dates.any(
      (date) => !date.isBefore(window.from) && !date.isAfter(window.to),
    );
  }
}

/// The list's orders, as on the website's sort menu.
enum IpoSort {
  live,
  gmp,
  gmpPercent,
  subscription,
  closingSoon,
  issueSize,
  minInvestment,
  price,
  openDate,
  closeDate,
  allotmentDate,
  listingDate,
  name;

  /// Orders by the grey market premium, which the site owner can hide.
  bool get usesGmp => this == gmp || this == gmpPercent;
}

/// What the reader has narrowed the list to.
///
/// Statuses and boards are sets, as on the site: choosing several is their
/// union ("open or upcoming"), and an empty set is no filter at all.
final class IpoFilter {
  const IpoFilter({
    this.statuses = const {},
    this.boards = const {},
    this.period = IpoPeriod.all,
    this.closingToday = false,
    this.query = '',
    this.sort = IpoSort.live,
  });

  final Set<IpoStatus> statuses;
  final Set<IpoBoard> boards;
  final IpoPeriod period;

  /// Only issues whose bidding ends today: the last call to apply.
  final bool closingToday;
  final String query;
  final IpoSort sort;

  /// How many filters the sheet has on, for the badge on its button.
  int get activeCount =>
      statuses.length +
      boards.length +
      (closingToday ? 1 : 0) +
      (period == IpoPeriod.all ? 0 : 1);

  bool get isDefault =>
      activeCount == 0 && query.trim().isEmpty && sort == IpoSort.live;

  IpoFilter copyWith({
    Set<IpoStatus>? statuses,
    Set<IpoBoard>? boards,
    IpoPeriod? period,
    bool? closingToday,
    String? query,
    IpoSort? sort,
  }) => IpoFilter(
    statuses: statuses ?? this.statuses,
    boards: boards ?? this.boards,
    period: period ?? this.period,
    closingToday: closingToday ?? this.closingToday,
    query: query ?? this.query,
    sort: sort ?? this.sort,
  );

  /// The sheet's part of the filter — everything but search and sort — taken
  /// from [draft], so applying the sheet never undoes a search typed above.
  IpoFilter withSheetOf(IpoFilter draft) => copyWith(
    statuses: draft.statuses,
    boards: draft.boards,
    period: draft.period,
    closingToday: draft.closingToday,
  );

  /// The sheet's part cleared, search and sort kept.
  IpoFilter get sheetCleared => withSheetOf(const IpoFilter());

  /// This filter as applied while GMP is hidden: a GMP sort, perhaps chosen
  /// before the switch was flipped, falls back to the live order.
  IpoFilter withoutGmp() => sort.usesGmp ? copyWith(sort: IpoSort.live) : this;

  @override
  bool operator ==(Object other) =>
      other is IpoFilter &&
      _sameSet(other.statuses, statuses) &&
      _sameSet(other.boards, boards) &&
      other.period == period &&
      other.closingToday == closingToday &&
      other.query == query &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(statuses),
    Object.hashAllUnordered(boards),
    period,
    closingToday,
    query,
    sort,
  );

  static bool _sameSet<T>(Set<T> a, Set<T> b) =>
      a.length == b.length && a.containsAll(b);
}

/// The filtered list, plus the counts the filter sheet shows.
final class FilteredIpos {
  const FilteredIpos({
    required this.ipos,
    required this.total,
    required this.statusCounts,
    required this.boardCounts,
    required this.closingTodayCount,
  });

  final List<Ipo> ipos;

  /// Every IPO in the list, before any filter: the "of 111" in the summary.
  final int total;

  /// Per status within the chosen boards, and per board within the chosen
  /// statuses — each group reflects what the other has narrowed, as on the
  /// site. Both are inside the period and the search.
  final Map<IpoStatus, int> statusCounts;
  final Map<IpoBoard, int> boardCounts;

  /// Issues closing today, whatever the period: an issue closing today is
  /// closing today whichever window is on screen.
  final int closingTodayCount;
}

final class FilterIpos {
  const FilterIpos();

  /// [sorted] must already be in [SortIpos] order; the live sort keeps it.
  FilteredIpos call(List<Ipo> sorted, IpoFilter filter, CalendarDate today) {
    final searched = _search(sorted, filter.query);
    final inWindow = [
      for (final ipo in searched)
        if (filter.period.contains(ipo, today)) ipo,
    ];

    bool boardMatches(Ipo ipo) =>
        filter.boards.isEmpty || filter.boards.contains(ipo.board);
    bool statusMatches(Ipo ipo) =>
        filter.statuses.isEmpty || filter.statuses.contains(ipo.status);
    bool closingMatches(Ipo ipo) =>
        !filter.closingToday || _closesOn(ipo, today);

    final statusCounts = <IpoStatus, int>{};
    final boardCounts = <IpoBoard, int>{};
    for (final ipo in inWindow) {
      if (boardMatches(ipo)) {
        statusCounts[ipo.status] = (statusCounts[ipo.status] ?? 0) + 1;
      }
      if (statusMatches(ipo)) {
        boardCounts[ipo.board] = (boardCounts[ipo.board] ?? 0) + 1;
      }
    }

    final visible = [
      for (final ipo in inWindow)
        if (boardMatches(ipo) && statusMatches(ipo) && closingMatches(ipo)) ipo,
    ];
    return FilteredIpos(
      ipos: _sorted(visible, filter.sort, today),
      total: sorted.length,
      statusCounts: statusCounts,
      boardCounts: boardCounts,
      closingTodayCount: sorted.where((ipo) => _closesOn(ipo, today)).length,
    );
  }

  static bool _closesOn(Ipo ipo, CalendarDate today) => ipo.closeDate == today;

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
      // A figure the reader cannot see must not match a search.
      if (Features.gmp) plain(ipo.gmp),
    ].whereType<String>().join(' ').toLowerCase();
  }

  /// A figure the issue does not have sorts last, whichever way. Ties keep
  /// the live order.
  static List<Ipo> _sorted(List<Ipo> ipos, IpoSort sort, CalendarDate today) {
    if (sort == IpoSort.live) return ipos;
    if (sort == IpoSort.name) {
      return [...ipos]..sort(
        (a, b) =>
            a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
      );
    }
    // Largest first, except where smaller is what the reader is after.
    final ascending =
        sort == IpoSort.closingSoon || sort == IpoSort.minInvestment;
    double? key(Ipo ipo) => switch (sort) {
      IpoSort.gmp => ipo.gmp,
      IpoSort.gmpPercent => ipo.gmpPercent,
      IpoSort.subscription => ipo.subscriptionTotal,
      // A countdown that has already passed has nothing left to count.
      IpoSort.closingSoon => switch (ipo.daysToMilestone(today)) {
        final days? when days >= 0 => days.toDouble(),
        _ => null,
      },
      IpoSort.issueSize => ipo.issueSizeCrore?.value,
      IpoSort.minInvestment => ipo.minInvestment,
      IpoSort.price => ipo.priceBandHigh,
      // Latest first, as on the website: a date is its day count.
      IpoSort.openDate => _day(ipo.openDate),
      IpoSort.closeDate => _day(ipo.closeDate),
      IpoSort.allotmentDate => _day(ipo.allotmentDate),
      IpoSort.listingDate => _day(ipo.listingDate),
      IpoSort.live || IpoSort.name => null,
    };
    final indexed = ipos.indexed.toList()
      ..sort((a, b) {
        final ka = key(a.$2);
        final kb = key(b.$2);
        if (ka == null && kb == null) return a.$1.compareTo(b.$1);
        if (ka == null) return 1;
        if (kb == null) return -1;
        final byValue = ascending ? ka.compareTo(kb) : kb.compareTo(ka);
        return byValue != 0 ? byValue : a.$1.compareTo(b.$1);
      });
    return [for (final (_, ipo) in indexed) ipo];
  }

  static double? _day(CalendarDate? date) => date == null
      ? null
      : DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch /
            Duration.millisecondsPerDay;
}
