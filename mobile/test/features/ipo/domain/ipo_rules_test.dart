import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/domain/usecases/gmp_series.dart';
import 'package:investor/features/ipo/domain/usecases/ipo_list_rules.dart';

import '../../../helpers/ipo_fixtures.dart';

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
}
