import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/errors/app_exception.dart';
import 'package:investor/core/errors/failure.dart';
import 'package:investor/core/result/result.dart';
import 'package:investor/features/ipo/data/datasources/ipo_local_data_source.dart';
import 'package:investor/features/ipo/data/datasources/ipo_remote_data_source.dart';
import 'package:investor/features/ipo/data/models/ipo_mapper.dart';
import 'package:investor/features/ipo/data/models/ipo_model.dart';
import 'package:investor/features/ipo/data/repositories/ipo_repository_impl.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/domain/repositories/ipo_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements IpoRemoteDataSource {}

class MockLocal extends Mock implements IpoLocalDataSource {}

/// Shaped like a live row from the `ipos` table.
Map<String, dynamic> row({String slug = 'vedant-poly-fabs-limited'}) => {
  'slug': slug,
  'name': 'Vedant Poly Fabs Limited',
  'short_name': 'Vedant Poly Fabs',
  'board': 'SME',
  'status': 'allotment',
  'symbol': 'VPFL',
  'price_band_low': 88.0,
  'price_band_high': '94',
  'lot_size': 1200,
  'min_investment': 112800,
  'issue_size_shares': 6030000,
  'gmp': 1.0,
  'gmp_updated_at': '2026-11-05T02:41:41.914861+00:00',
  'open_date': '2026-11-02',
  'close_date': '2026-11-04',
  'listing_date': '2026-11-09',
  'registrar': 'Cameo Corporate Services Limited',
  'registrar_url': 'https://ipo.cameoindia.com/',
  'lead_managers': ['Affinity Global Capital Market Private Limited', ''],
  'subscription_total': 1.85,
  'locked': <String>[],
  'details': {
    'about': 'Makes flexible packaging.',
    'sector': 'Packaging',
    'exchanges': ['NSE', 'BSE'],
    'strengths': ['Scraped strength'],
    'issue_split': {'ofs_shares': 603600, 'fresh_shares': 5426400},
    'financials': {
      'rows': {
        'revenue': [115.31, 81.58, 49.73],
        'profit': [10.97, 4.56],
        'junk': 'not a list',
      },
      'unit': 'cr',
      'periods': ['31 Mar 2026', '31 Mar 2025', '31 Mar 2024'],
    },
  },
  'manual': {
    'strengths': ['Checked by hand'],
  },
};

void main() {
  group('IpoModel → Ipo', () {
    test('reads a live-shaped row, numbers given as text included', () {
      final ipo = IpoModel.fromJson(row()).toEntity();
      expect(ipo.board, IpoBoard.sme);
      expect(ipo.status, IpoStatus.allotment);
      expect(ipo.priceBandHigh, 94);
      expect(ipo.openDate.toString(), '2026-11-02');
      expect(ipo.gmpUpdatedAt, DateTime.utc(2026, 11, 5, 2, 41, 41, 914, 861));
      expect(ipo.leadManagers, [
        'Affinity Global Capital Market Private Limited',
      ]);
      expect(ipo.details.exchanges, ['NSE', 'BSE']);
      // The stored one-lot figure is stale; SME is two lots.
      expect(ipo.minInvestment, 225600);
    });

    test('hand-written content wins over scraped', () {
      final ipo = IpoModel.fromJson(row()).toEntity();
      expect(ipo.details.strengths, ['Checked by hand']);
      expect(ipo.details.about, 'Makes flexible packaging.');
    });

    test('stray backslashes from older scrapes are not shown', () {
      final ipo = IpoModel.fromJson({
        ...row(),
        'manual': null,
        'details': {
          'about': r'\\ Makes CNC machines.',
          'strengths': [
            r'Wide range of machines.\\',
            r'\\',
            r'\n Strong in-house R&D. \n',
            r'\nnew plant in Pune',
          ],
        },
      }).toEntity();
      expect(ipo.details.about, 'Makes CNC machines.');
      expect(ipo.details.strengths, [
        'Wide range of machines.',
        'Strong in-house R&D.',
        'new plant in Pune',
      ]);
    });

    test('financials are padded to the periods and junk is dropped', () {
      final financials = IpoModel.fromJson(
        row(),
      ).toEntity().details.financials!;
      expect(financials.rows.keys, ['revenue', 'profit']);
      expect(financials.rows['profit'], [10.97, 4.56, null]);
    });

    test('unknown status and odd values do not break the row', () {
      final ipo = IpoModel.fromJson({
        'slug': 'x',
        'name': 'X',
        'status': 'withdrawn',
        'gmp': 'n/a',
        'open_date': 'TBA',
        'registrar_url': 'javascript:alert(1)',
        'details': 'oops',
      }).toEntity();
      expect(ipo.status, IpoStatus.unknown);
      expect(ipo.gmp, isNull);
      expect(ipo.openDate, isNull);
      expect(ipo.registrarUrl, isNull);
      expect(ipo.details.about, isNull);
    });
  });

  group('IpoRepositoryImpl', () {
    late MockRemote remote;
    late MockLocal local;
    late IpoRepositoryImpl repository;
    final now = DateTime.utc(2026, 11, 8, 4);

    setUpAll(() => registerFallbackValue(DateTime(2000)));

    setUp(() {
      remote = MockRemote();
      local = MockLocal();
      repository = IpoRepositoryImpl(
        remote: remote,
        local: local,
        clock: () => now,
      );
      when(() => local.write(any(), any())).thenAnswer((_) async {});
    });

    test('fetches, caches, and skips a malformed row', () async {
      final rows = [
        row(),
        {'slug': 'no-name'},
      ];
      when(() => remote.fetchIpos()).thenAnswer((_) async => rows);

      final result = await repository.getIpos();

      final snapshot = (result as Ok<IpoListSnapshot>).value;
      expect(snapshot.ipos.single.slug, 'vedant-poly-fabs-limited');
      expect(snapshot.fromCache, isFalse);
      verify(() => local.write(rows, now)).called(1);
    });

    test('offline, serves the saved list and says so', () async {
      when(
        () => remote.fetchIpos(),
      ).thenThrow(const NetworkException('offline'));
      final savedAt = DateTime.utc(2026, 11, 7, 20);
      when(() => local.read()).thenReturn((rows: [row()], savedAt: savedAt));

      final snapshot =
          ((await repository.getIpos()) as Ok<IpoListSnapshot>).value;
      expect(snapshot.fromCache, isTrue);
      expect(snapshot.fetchedAt, savedAt);
    });

    test('offline with nothing saved is a failure', () async {
      when(
        () => remote.fetchIpos(),
      ).thenThrow(const NetworkException('offline'));
      when(() => local.read()).thenReturn(null);
      final result = await repository.getIpos();
      expect((result as Err<IpoListSnapshot>).failure, isA<NetworkFailure>());
    });

    test('a detail offline falls back to the saved list row', () async {
      when(() => remote.fetchIpo(any())).thenThrow(const NetworkException('x'));
      when(() => local.read()).thenReturn((rows: [row()], savedAt: now));
      final result = await repository.getIpo('vedant-poly-fabs-limited');
      expect((result as Ok<Ipo>).value.name, 'Vedant Poly Fabs Limited');
    });

    test('an IPO the server does not have is not found, not stale', () async {
      when(() => remote.fetchIpo(any())).thenAnswer((_) async => null);
      final result = await repository.getIpo('nope');
      final failure = (result as Err<Ipo>).failure as ServerFailure;
      expect(failure.statusCode, 404);
      verifyNever(() => local.read());
    });

    test('GMP history comes back oldest first', () async {
      when(() => remote.fetchGmpHistory(any())).thenAnswer(
        (_) async => [
          {'gmp': 12, 'recorded_at': '2026-11-07T06:00:00Z'},
          {'gmp': null, 'recorded_at': '2026-11-06T12:00:00Z'},
          {'gmp': 8, 'recorded_at': '2026-11-06T06:00:00Z'},
        ],
      );
      final points =
          ((await repository.getGmpHistory('x')) as Ok<List<GmpPoint>>).value;
      expect(points.map((p) => p.gmp), [8, 12]);
    });
  });
}
