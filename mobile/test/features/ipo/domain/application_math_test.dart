import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/ipo/data/models/ipo_mapper.dart';
import 'package:investor/features/ipo/data/models/ipo_model.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/domain/usecases/application_math.dart';

import '../../../helpers/ipo_fixtures.dart';

Ipo withBook(Ipo ipo, List<CategoryRow> rows, {IpoStatus? status}) => Ipo(
  slug: ipo.slug,
  name: ipo.name,
  board: ipo.board,
  status: status ?? ipo.status,
  priceBandHigh: ipo.priceBandHigh,
  lotSize: ipo.lotSize,
  subscriptionRetail: ipo.subscriptionRetail,
  details: IpoDetails(categoryBook: CategoryBook(rows: rows)),
);

void main() {
  group('lotLadder', () {
    test('mainboard: retail up to ₹2L, sHNI to ₹10L, then bHNI', () {
      // 50 shares × ₹300 = ₹15,000 a lot.
      final rungs = lotLadder(openMainboard());
      expect(rungs.map((r) => (r.kind, r.lots, r.amount)), [
        (LotRungKind.retailMin, 1, 15000),
        (LotRungKind.retailMax, 13, 195000),
        (LotRungKind.shniMin, 14, 210000),
        (LotRungKind.shniMax, 66, 990000),
        (LotRungKind.bhniMin, 67, 1005000),
      ]);
    });

    test('SME: individuals apply for two lots, NII starts at three', () {
      // 1,200 shares × ₹94 = ₹1,12,800 a lot.
      final rungs = lotLadder(upcomingSme());
      expect(rungs.map((r) => (r.kind, r.lots)), [
        (LotRungKind.individualMin, 2),
        (LotRungKind.shniMin, 3),
        (LotRungKind.shniMax, 8),
        (LotRungKind.bhniMin, 9),
      ]);
      expect(rungs.first.amount, 225600);
      expect(rungs.first.shares, 2400);
    });

    test('a very dear lot is shown once, not as two rungs', () {
      const ipo = Ipo(
        slug: 'x',
        name: 'X',
        lotSize: 1000,
        priceBandHigh: 1200, // ₹12 lakh a lot
      );
      final rungs = lotLadder(ipo);
      expect(rungs.map((r) => r.lots), [1]);
    });

    test('no lot size or band, no table', () {
      expect(lotLadder(const Ipo(slug: 'x', name: 'X')), isEmpty);
    });
  });

  group('allotmentChance', () {
    test('reads retail subscription while it still matters', () {
      final chance = allotmentChance(openMainboard())!; // retail 1.5x
      expect(chance.level, ChanceLevel.good);
      expect(chance.oneIn, 2);
    });

    test('prefers the category book, and covers sHNI', () {
      final ipo = withBook(openMainboard(), const [
        CategoryRow(key: 'retail', times: 58.44),
        CategoryRow(key: 'nii_small', times: 0.8),
      ]);
      final retail = allotmentChance(ipo)!;
      expect(retail.oneIn, 58);
      expect(retail.level, ChanceLevel.veryLow);
      final shni = allotmentChance(ipo, category: 'nii_small')!;
      expect(shni.oneIn, isNull);
      expect(shni.level, ChanceLevel.high);
    });

    test('nothing once listed, or with no figure', () {
      final listed = withBook(openMainboard(), const [
        CategoryRow(key: 'retail', times: 4),
      ], status: IpoStatus.listed);
      expect(allotmentChance(listed), isNull);
      expect(allotmentChance(upcomingSme()), isNull);
    });
  });

  test('demand in crore at the top of the band', () {
    final ipo = openMainboard(); // ₹300
    expect(
      demandCrore(ipo, const CategoryRow(key: 'retail', bid: 1000000)),
      30,
    );
    expect(demandCrore(ipo, const CategoryRow(key: 'retail')), isNull);
  });

  test('the mapper reads the book, documents and registrar contact', () {
    final ipo = IpoModel.fromJson({
      'slug': 'dasra',
      'name': 'Dasra Healthcare Limited',
      'details': {
        'category_bids': {
          'at': '15-Dec-2026 13:20:31 IST',
          'scope': 'nse',
          'rows': [
            {'key': 'nii', 'bid': 795000, 'applications': 73},
            {'key': 'nii_small', 'bid': '219600', 'applications': 51},
            {'label': 'no key'},
          ],
        },
        'rhp_url': 'https://nsearchives.nseindia.com/content/ipo/RHP.zip',
        'forms_url': 'not a url',
        'registrar_contact': 'Desk , +91 22 0000 0000 , ipo@example.com',
      },
    }).toEntity();
    final book = ipo.details.categoryBook!;
    expect(book.rows.map((r) => r.key), ['nii', 'nii_small']);
    expect(book.row('nii_small')!.bid, 219600);
    expect(book.row('nii_small')!.nested, isTrue);
    expect(book.allExchanges, isFalse);
    expect(book.at, '15-Dec-2026 13:20:31 IST');
    expect(ipo.details.documents.map((d) => d.kind), [IpoDocumentKind.rhp]);
    expect(ipo.details.registrarContact, startsWith('Desk'));
  });

  group('applicationCount', () {
    const ipo = Ipo(
      slug: 'atomberg',
      name: 'Atomberg',
      priceBandHigh: 127,
      lotSize: 118,
    );

    test('NSE\'s own count wins and is not an estimate', () {
      final c = applicationCount(
        ipo,
        const CategoryRow(key: 'retail', bid: 1000000, applications: 4321),
      );
      expect(c, (count: 4321, estimated: false));
    });

    test('otherwise the most there could be, per smallest application', () {
      // Retail: one lot of 118.
      expect(
        applicationCount(ipo, const CategoryRow(key: 'retail', bid: 609862114)),
        (count: 5168323, estimated: true),
      );
      // sHNI starts one lot above the ₹2 lakh retail cap: 14 lots.
      expect(
        applicationCount(
          ipo,
          const CategoryRow(key: 'nii_small', bid: 439733136),
        )!.count,
        439733136 ~/ (14 * 118),
      );
      // bHNI starts one lot above ₹10 lakh: 67 lots.
      expect(
        applicationCount(
          ipo,
          const CategoryRow(key: 'nii_big', bid: 1154957922),
        )!.count,
        1154957922 ~/ (67 * 118),
      );
    });

    test('nothing for QIBs, or without a lot or a bid', () {
      expect(
        applicationCount(ipo, const CategoryRow(key: 'qib', bid: 99999)),
        isNull,
      );
      expect(
        applicationCount(
          const Ipo(slug: 'x', name: 'X'),
          const CategoryRow(key: 'retail', bid: 5000),
        ),
        isNull,
      );
      expect(applicationCount(ipo, const CategoryRow(key: 'retail')), isNull);
    });
  });

  test('the mapper reads KPIs, valuation and peers', () {
    final ipo = IpoModel.fromJson({
      'slug': 'carlsberg',
      'name': 'Carlsberg India Limited',
      'details': {
        'kpis': {
          'periods': ['Sep 30, 2026', 'Mar 31, 2026'],
          'rows': [
            {
              'key': 'roe',
              'unit': '%',
              'values': [12.5, '18.2'],
            },
            {
              'key': 'debt_equity',
              'unit': 'x',
              'values': [0.4],
            },
            {
              'key': 'ronw',
              'unit': '%',
              'values': [null, null],
            },
          ],
          'valuation': {
            'eps': [-2.89, 'negative'],
            'pe': [null, 41.2],
            'market_cap_cr': 24485.35,
          },
        },
        'peers': [
          {'name': 'Carlsberg India', 'subject': true, 'pe': null},
          {'name': 'United Breweries', 'pe': 98.4, 'ronw': 10.2},
        ],
      },
    }).toEntity();
    final kpis = ipo.details.kpis!;
    expect(kpis.rows.map((r) => r.key), ['roe', 'debt_equity']);
    expect(kpis.rows.first.values[1]!.value, 18.2);
    expect(kpis.rows[1].unit, KpiUnit.times);
    expect(kpis.rows[1].values, hasLength(2)); // padded to the periods
    expect(kpis.eps!.$1!.isBelowZero, isTrue);
    expect(kpis.eps!.$2!.negative, isTrue);
    expect(kpis.pe!.$1, isNull);
    expect(kpis.marketCapCrore, 24485.35);
    expect(ipo.details.peers.map((p) => p.subject), [true, false]);
    expect(ipo.details.peers.last.pe, 98.4);
  });

  test('peers alone, with nobody to compare against, are dropped', () {
    final ipo = IpoModel.fromJson({
      'slug': 'x',
      'name': 'X',
      'details': {
        'peers': [
          {'name': 'X', 'subject': true},
        ],
        'kpis': {'periods': [], 'rows': []},
      },
    }).toEntity();
    expect(ipo.details.peers, isEmpty);
    expect(ipo.details.kpis, isNull);
  });
}
