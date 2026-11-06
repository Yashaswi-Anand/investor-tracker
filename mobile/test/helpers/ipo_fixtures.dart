import 'package:investor/core/utils/calendar_date.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';

CalendarDate d(String iso) => CalendarDate.tryParse(iso)!;

/// A mainboard issue open on 8 Nov 2026, closing on the 10th.
Ipo openMainboard({
  String slug = 'alpha-tech',
  String name = 'Alpha Tech Limited',
  double? gmp = 30,
  String close = '2026-11-10',
}) => Ipo(
  slug: slug,
  name: name,
  shortName: name.replaceAll(' Limited', ''),
  status: IpoStatus.open,
  symbol: 'ALPHA',
  priceBandLow: 285,
  priceBandHigh: 300,
  lotSize: 50,
  gmp: gmp,
  openDate: d('2026-11-06'),
  closeDate: d(close),
  listingDate: d('2026-11-13'),
  subscriptionQib: 3.2,
  subscriptionRetail: 1.5,
  subscriptionTotal: 2.1,
  registrar: 'KFin Technologies Limited',
  registrarUrl: 'https://ipostatus.kfintech.com/',
);

/// An SME issue opening on the 12th.
Ipo upcomingSme({String slug = 'beta-foods', double? gmp = 12}) => Ipo(
  slug: slug,
  name: 'Beta Foods Limited',
  shortName: 'Beta Foods',
  board: IpoBoard.sme,
  status: IpoStatus.upcoming,
  priceBandLow: 88,
  priceBandHigh: 94,
  lotSize: 1200,
  gmp: gmp,
  openDate: d('2026-11-12'),
  closeDate: d('2026-11-14'),
);

Ipo listedIpo({String slug = 'gamma-steel', String listing = '2026-11-03'}) =>
    Ipo(
      slug: slug,
      name: 'Gamma Steel Limited',
      shortName: 'Gamma Steel',
      status: IpoStatus.listed,
      priceBandHigh: 120,
      lotSize: 125,
      openDate: d('2026-10-27'),
      closeDate: d('2026-10-29'),
      listingDate: d(listing),
      listingPrice: 138,
      listingGainPct: 15,
    );
