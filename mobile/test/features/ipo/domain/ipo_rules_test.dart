import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/utils/calendar_date.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/domain/usecases/gmp_series.dart';
import 'package:investor/features/ipo/domain/usecases/ipo_list_rules.dart';

import '../../../helpers/ipo_fixtures.dart';

/// An issue with only what the subscription rankings read.
Ipo subscribed(
  String slug,
  IpoStatus status,
  double? total, {
  IpoBoard board = IpoBoard.mainboard,
}) => Ipo(
  slug: slug,
  name: slug,
  status: status,
  board: board,
  subscriptionTotal: total,
);

List<String> slugs(Iterable<Ipo> ipos) => [for (final ipo in ipos) ipo.slug];

void main() {
  final today = d('2026-11-08');

  group('Ipo derived figures', () {
    test('SME minimum is two lots at the top of the band', () {
      final ipo = upcomingSme();
      expect(ipo.minLots, 2);
      expect(ipo.minInvestment, 225600);
      expect(ipo.minShares, 2400);
    });

    test('mainboard minimum is one lot', () {
      expect(openMainboard().minInvestment, 15000);
    });

    test('a locked minimum is kept as a person entered it', () {
      const ipo = Ipo(
        slug: 'x',
        name: 'X',
        priceBandHigh: 100,
        lotSize: 10,
        storedMinInvestment: 1234,
        locked: {'min_investment'},
      );
      expect(ipo.minInvestment, 1234);
    });

    test('estimated listing and GMP % come from band and GMP', () {
      final ipo = openMainboard();
      expect(ipo.estimatedListing, 330);
      expect(ipo.gmpPercent, closeTo(10, 0.001));
      expect(openMainboard(gmp: null).estimatedListing, isNull);
    });

    test('issue size: fresh plus OFS beats the prose', () {
      const ipo = Ipo(
        slug: 'x',
        name: 'X',
        issueSizeText: 'Fresh issue of ₹60 crore and an offer for sale',
        details: IpoDetails(
          issueSplit: IssueSplit(freshCrore: 60, ofsCrore: 368),
        ),
      );
      expect(ipo.issueSizeCrore, (value: 428.0, exact: true));
    });

    test('issue size from shares is approximate', () {
      const ipo = Ipo(
        slug: 'x',
        name: 'X',
        priceBandHigh: 94,
        details: IpoDetails(
          issueSplit: IssueSplit(freshShares: 5426400, ofsShares: 603600),
        ),
      );
      final size = ipo.issueSizeCrore!;
      expect(size.exact, isFalse);
      expect(size.value, closeTo(56.68, 0.01));
    });

    test('issue size from prose in million', () {
      const ipo = Ipo(slug: 'x', name: 'X', issueSizeText: 'Rs 1,500 million');
      expect(ipo.issueSizeCrore, (value: 150.0, exact: true));
    });

    test('countdown counts to the milestone of the current stage', () {
      expect(openMainboard().daysToMilestone(today), 2);
      expect(upcomingSme().daysToMilestone(today), 4);
      // A date already past means the scraper is behind; no countdown.
      expect(openMainboard(close: '2026-11-07').daysToMilestone(today), isNull);
      expect(listedIpo().daysToMilestone(today), isNull);
    });
  });

  group('SortIpos', () {
    test('live first, nearest countdown first, newest listing first', () {
      final sorted = const SortIpos()([
        listedIpo(slug: 'old-listing', listing: '2026-10-20'),
        upcomingSme(),
        openMainboard(slug: 'closes-later', close: '2026-11-12'),
        listedIpo(slug: 'new-listing', listing: '2026-11-05'),
        openMainboard(slug: 'closes-sooner', close: '2026-11-09'),
      ], today);
      expect(sorted.map((ipo) => ipo.slug), [
        'closes-sooner',
        'closes-later',
        'beta-foods',
        'new-listing',
        'old-listing',
      ]);
    });
  });

  group('FilterIpos', () {
    final sorted = const SortIpos()([
      openMainboard(),
      upcomingSme(),
      listedIpo(),
    ], today);

    test('counts each row of chips within the other', () {
      final result = const FilterIpos()(
        sorted,
        const IpoFilter(boards: {IpoBoard.sme}),
        today,
      );
      expect(result.ipos.map((ipo) => ipo.slug), ['beta-foods']);
      expect(result.total, 3);
      expect(result.statusCounts[IpoStatus.upcoming], 1);
      expect(result.statusCounts[IpoStatus.open], isNull);
      expect(result.boardCounts[IpoBoard.sme], 1);
      expect(result.boardCounts[IpoBoard.mainboard], 2);
    });

    test('search matches every word, numbers unformatted', () {
      List<String> search(String query) => const FilterIpos()(
        sorted,
        IpoFilter(query: query),
        today,
      ).ipos.map((ipo) => ipo.slug).toList();
      expect(search('beta sme'), ['beta-foods']);
      expect(search('1200'), ['beta-foods']);
      expect(search('alpha listed'), isEmpty);
      expect(search('ALPHA'), ['alpha-tech']);
    });

    test('sorting by GMP puts issues without one last', () {
      final result = const FilterIpos()(
        sorted,
        const IpoFilter(sort: IpoSort.gmp),
        today,
      );
      expect(result.ipos.map((ipo) => ipo.slug), [
        'alpha-tech',
        'beta-foods',
        'gamma-steel',
      ]);
    });
    test('several statuses are their union', () {
      final result = const FilterIpos()(
        sorted,
        const IpoFilter(statuses: {IpoStatus.open, IpoStatus.listed}),
        today,
      );
      expect(result.ipos.map((ipo) => ipo.slug), ['alpha-tech', 'gamma-steel']);
    });

    test('closing today keeps only issues whose bidding ends today', () {
      final closing = [
        for (final ipo in sorted)
          if (ipo.closeDate == today) ipo.slug,
      ];
      final result = const FilterIpos()(
        sorted,
        const IpoFilter(closingToday: true),
        today,
      );
      expect(result.ipos.map((ipo) => ipo.slug), closing);
      expect(result.closingTodayCount, closing.length);
    });

    test('a filter set equals itself whatever the order', () {
      expect(
        const IpoFilter(statuses: {IpoStatus.open, IpoStatus.listed}),
        const IpoFilter(statuses: {IpoStatus.listed, IpoStatus.open}),
      );
      expect(
        const IpoFilter(
          statuses: {IpoStatus.open, IpoStatus.listed},
        ).activeCount,
        2,
      );
    });

    test('company sort is A to Z', () {
      final result = const FilterIpos()(
        sorted,
        const IpoFilter(sort: IpoSort.name),
        today,
      );
      expect(result.ipos.map((ipo) => ipo.slug), [
        'alpha-tech',
        'beta-foods',
        'gamma-steel',
      ]);
    });

    test('date sorts put the latest first and undated issues last', () {
      const ipos = [
        Ipo(
          slug: 'early',
          name: 'Early',
          listingDate: CalendarDate(2026, 12, 2),
        ),
        Ipo(slug: 'none', name: 'None'),
        Ipo(
          slug: 'late',
          name: 'Late',
          listingDate: CalendarDate(2026, 12, 24),
        ),
      ];
      final result = const FilterIpos()(
        ipos,
        const IpoFilter(sort: IpoSort.listingDate),
        today,
      );
      expect(result.ipos.map((ipo) => ipo.slug), ['late', 'early', 'none']);
    });

    test('price sort is the top of the band, high to low', () {
      const ipos = [
        Ipo(slug: 'cheap', name: 'Cheap', priceBandHigh: 72),
        Ipo(slug: 'dear', name: 'Dear', priceBandHigh: 819),
      ];
      final result = const FilterIpos()(
        ipos,
        const IpoFilter(sort: IpoSort.price),
        today,
      );
      expect(result.ipos.first.slug, 'dear');
    });
  });

  group('HotIpos', () {
    test('upcoming first by GMP %, topped up with open issues', () {
      final picks = const HotIpos()([
        listedIpo(),
        openMainboard(),
        upcomingSme(),
      ]);
      // One upcoming issue is fewer than three, so the open one joins.
      expect(picks.map((ipo) => ipo.slug), ['beta-foods', 'alpha-tech']);
    });

    test('never picks an issue without a positive GMP', () {
      expect(const HotIpos()([listedIpo()]), isEmpty);
    });
  });

  group('HighRatedIpos', () {
    test('open issues only, by total subscription', () {
      final picks = const HighRatedIpos()([
        subscribed('low', IpoStatus.open, 1.5),
        subscribed('high', IpoStatus.open, 40),
        subscribed('upcoming', IpoStatus.upcoming, null),
        subscribed('closed', IpoStatus.closed, 300),
        subscribed('allotment', IpoStatus.allotment, 150),
        subscribed('listed', IpoStatus.listed, 500),
      ]);
      expect(slugs(picks), ['high', 'low']);
    });

    test('only a positive subscription counts, and the limit holds', () {
      final picks = const HighRatedIpos(limit: 2)([
        subscribed('none', IpoStatus.open, null),
        subscribed('zero', IpoStatus.open, 0),
        subscribed('a', IpoStatus.open, 3),
        subscribed('b', IpoStatus.open, 5),
        subscribed('c', IpoStatus.open, 4),
      ]);
      expect(slugs(picks), ['b', 'c']);
      expect(const HighRatedIpos()([listedIpo(), upcomingSme()]), isEmpty);
    });
  });

  group('UpcomingAllotments', () {
    Ipo waiting(
      String slug,
      String? allotment, {
      IpoStatus status = IpoStatus.closed,
    }) => Ipo(
      slug: slug,
      name: slug,
      status: status,
      allotmentDate: allotment == null ? null : d(allotment),
    );
    const pick = UpcomingAllotments();

    test('today and later, soonest first, then by name', () {
      final picks = pick([
        waiting('later', '2026-11-12'),
        waiting('b', '2026-11-09'),
        waiting('yesterday', '2026-11-07'),
        waiting('a', '2026-11-09'),
        waiting('today', '2026-11-08', status: IpoStatus.allotment),
        waiting('done', '2026-11-06', status: IpoStatus.allotment),
        waiting('undated', null),
      ], today);
      expect(slugs(picks), ['today', 'a', 'b', 'later']);
    });

    test('only issues whose bidding is over', () {
      final picks = pick([
        for (final status in IpoStatus.values)
          waiting(status.name, '2026-11-10', status: status),
      ], today);
      expect(slugs(picks), ['allotment', 'closed']);
    });

    test('the day turns at midnight in India, not on the phone', () {
      final ipos = [waiting('x', '2026-12-28')];
      List<Ipo> at(DateTime utc) => pick(ipos, CalendarDate.istOf(utc));
      // 23:59 IST on the 28th, then 00:00 IST on the 29th.
      expect(at(DateTime.utc(2026, 12, 28, 18, 29)), hasLength(1));
      expect(at(DateTime.utc(2026, 12, 28, 18, 30)), isEmpty);
      // Across the year's end.
      final january = [waiting('y', '2027-01-01')];
      expect(pick(january, d('2026-12-31')), hasLength(1));
      expect(pick(january, d('2027-01-02')), isEmpty);
    });
  });

  group('CarouselIpos', () {
    test('only open and upcoming issues, however few there are', () {
      final picks = const CarouselIpos()([
        subscribed('closed', IpoStatus.closed, 300),
        subscribed('allotment', IpoStatus.allotment, 150),
        subscribed('listed', IpoStatus.listed, 500),
        subscribed('upcoming', IpoStatus.upcoming, null),
        subscribed('open', IpoStatus.open, 2),
      ]);
      expect(slugs(picks), ['open', 'upcoming']);
      expect(const CarouselIpos()([listedIpo()]), isEmpty);
    });

    test('open by subscription, one with no figure after a zero', () {
      final picks = const CarouselIpos()([
        subscribed('none', IpoStatus.open, null),
        subscribed('zero', IpoStatus.open, 0),
        subscribed('low', IpoStatus.open, 1.5),
        subscribed('high', IpoStatus.open, 40),
      ]);
      expect(slugs(picks), ['high', 'low', 'zero', 'none']);
    });

    test('many open issues still leave room for upcoming ones', () {
      final open = [
        for (var i = 9; i > 0; i--)
          subscribed('o$i', IpoStatus.open, i.toDouble()),
      ];
      final upcoming = [
        for (var i = 1; i < 4; i++) subscribed('u$i', IpoStatus.upcoming, null),
      ];
      const pick = CarouselIpos();
      expect(slugs(pick([...upcoming, ...open])), [
        'o9',
        'o8',
        'o7',
        'o6',
        'u1',
        'u2',
      ]);
      expect(pick(open), hasLength(6));
      expect(pick(upcoming), hasLength(3));
    });
  });

  group('IpoFilter.withoutGmp', () {
    test('a GMP sort falls back to the live order', () {
      for (final sort in [IpoSort.gmp, IpoSort.gmpPercent]) {
        expect(
          IpoFilter(sort: sort, query: 'x').withoutGmp(),
          const IpoFilter(query: 'x'),
        );
      }
    });

    test('any other sort is kept', () {
      const filter = IpoFilter(sort: IpoSort.subscription);
      expect(filter.withoutGmp(), filter);
    });

    test('FilterIpos with a GMP sort hidden keeps the live order', () {
      final sorted = [
        openMainboard(slug: 'small', gmp: 3),
        openMainboard(slug: 'big', gmp: 60),
      ];
      final hidden = const FilterIpos()(
        sorted,
        const IpoFilter(sort: IpoSort.gmp).withoutGmp(),
        today,
      );
      expect(slugs(hidden.ipos), ['small', 'big']);
    });
  });

  group('IpoPeriod', () {
    test('weeks start on Monday and months end on their last day', () {
      // 2026-11-08 is a Sunday.
      final week = IpoPeriod.thisWeek.range(today)!;
      expect(week.from, d('2026-11-02'));
      expect(week.to, d('2026-11-08'));
      final lastWeek = IpoPeriod.lastWeek.range(today)!;
      expect(lastWeek.from, d('2026-10-26'));
      final month = IpoPeriod.thisMonth.range(today)!;
      expect(month.from, d('2026-11-01'));
      expect(month.to, d('2026-11-30'));
      final lastMonth = IpoPeriod.lastMonth.range(d('2026-03-15'))!;
      expect(lastMonth.from, d('2026-02-01'));
      expect(lastMonth.to, d('2026-02-28'));
      final january = IpoPeriod.lastMonth.range(d('2027-01-10'))!;
      expect(january.from, d('2026-12-01'));
      expect(IpoPeriod.all.range(today), isNull);
    });
  });

  group('GMP series', () {
    test('keeps the last reading of each IST day', () {
      final days = dailyGmpSeries([
        GmpPoint(gmp: 10, recordedAt: DateTime.utc(2026, 11, 6, 4)),
        GmpPoint(gmp: 14, recordedAt: DateTime.utc(2026, 11, 6, 12)),
        // 19:00 UTC on the 6th is 00:30 IST on the 7th.
        GmpPoint(gmp: 20, recordedAt: DateTime.utc(2026, 11, 6, 19)),
      ]);
      expect(days.map((day) => (day.date.toString(), day.gmp)), [
        ('2026-11-06', 14.0),
        ('2026-11-07', 20.0),
      ]);
    });

    test('trend delta compares the last two days', () {
      final trends = gmpTrends([
        GmpSnapshot(
          slug: 'a',
          gmp: 10,
          recordedAt: DateTime.utc(2026, 11, 6, 6),
        ),
        GmpSnapshot(
          slug: 'a',
          gmp: 16,
          recordedAt: DateTime.utc(2026, 11, 7, 6),
        ),
        GmpSnapshot(
          slug: 'b',
          gmp: 5,
          recordedAt: DateTime.utc(2026, 11, 7, 6),
        ),
      ]);
      expect(trends['a']!.delta, 6);
      expect(trends['a']!.spark, [10, 16]);
      expect(trends['b']!.delta, isNull);
    });
  });

  test('market summary picks the best GMP % per board', () {
    final summary = MarketSummary.of([
      openMainboard(slug: 'small', gmp: 3),
      openMainboard(slug: 'big', gmp: 60),
      upcomingSme(),
      listedIpo(),
    ]);
    expect(summary.open.length, 2);
    expect(summary.upcoming.single.slug, 'beta-foods');
    expect(summary.topMainboard!.slug, 'big');
    expect(summary.topSme!.slug, 'beta-foods');
  });

  test('market summary picks the most subscribed issue per board', () {
    final summary = MarketSummary.of([
      subscribed('open-main', IpoStatus.open, 4),
      subscribed('closed-main', IpoStatus.closed, 90),
      subscribed('closed-sme', IpoStatus.closed, 12, board: IpoBoard.sme),
      subscribed('allot-sme', IpoStatus.allotment, 30, board: IpoBoard.sme),
      subscribed('listed-sme', IpoStatus.listed, 400, board: IpoBoard.sme),
    ]);
    // A board with nothing open has no leader; closed ones never fill in.
    expect(summary.topSubscribedMainboard!.slug, 'open-main');
    expect(summary.topSubscribedSme, isNull);
    expect(slugs(summary.subscriptionLeaders), ['open-main']);
    expect(MarketSummary.of([listedIpo()]).topSubscribedMainboard, isNull);
  });

  test('market summary leaders read highest first, whatever the board', () {
    // Beta Foods' GMP is 12.8% of its price, Alpha Tech's 10%.
    final byGmp = MarketSummary.of([openMainboard(), upcomingSme()]);
    expect(slugs(byGmp.gmpLeaders), ['beta-foods', 'alpha-tech']);
    // Mainboard ahead when it is the bigger figure.
    final mainboardAhead = MarketSummary.of([
      openMainboard(gmp: 60),
      upcomingSme(),
    ]);
    expect(slugs(mainboardAhead.gmpLeaders), ['alpha-tech', 'beta-foods']);

    final bySubscription = MarketSummary.of([
      subscribed('main', IpoStatus.open, 4),
      subscribed('sme', IpoStatus.open, 40, board: IpoBoard.sme),
    ]);
    expect(slugs(bySubscription.subscriptionLeaders), ['sme', 'main']);
    final single = MarketSummary.of([subscribed('main', IpoStatus.open, 4)]);
    expect(slugs(single.subscriptionLeaders), ['main']);
  });
}
