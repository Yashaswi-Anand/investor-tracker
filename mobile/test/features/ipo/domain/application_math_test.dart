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
}
