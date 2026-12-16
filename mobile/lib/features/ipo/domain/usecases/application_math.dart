import 'dart:math' as math;

import '../entities/ipo.dart';

/// What an application costs in each investor category, and the odds of a
/// retail application being allotted. Arithmetic over figures we already
/// hold; nothing here is fetched.
///
/// SEBI splits a book by the RUPEE VALUE of a bid: up to ₹2 lakh is retail,
/// ₹2–10 lakh small HNI (sNII), above ₹10 lakh big HNI (bNII). On an SME
/// issue the smallest application is two lots and individuals applying for
/// exactly that minimum form their own pool, drawn by lottery like retail.
/// Priced at the top of the band, which is what a cut-off bid pays.

const double retailCap = 200000;
const double shniCap = 1000000;

enum LotRungKind {
  retailMin,
  retailMax,
  individualMin,
  shniMin,
  shniMax,
  bhniMin,
}

final class LotRung {
  const LotRung(this.kind, this.lots, this.shares, this.amount);

  final LotRungKind kind;
  final int lots;
  final int shares;
  final double amount;
}

/// The cheapest and dearest application per category. Empty without a lot
/// size and a band: no table is better than one built on a guess.
List<LotRung> lotLadder(Ipo ipo) {
  final lot = ipo.lotSize;
  final price = ipo.priceBandHigh;
  if (lot == null || price == null || lot <= 0 || price <= 0) return const [];
  final perLot = lot * price;
  int under(double cap) => (cap / perLot).floor();
  LotRung? rung(LotRungKind kind, int lots) =>
      lots > 0 ? LotRung(kind, lots, lots * lot, lots * perLot) : null;

  final shniMax = under(shniCap);
  final List<LotRung?> rows;
  if (ipo.board == IpoBoard.sme) {
    // SME: individuals apply for exactly the minimum (two lots); anything
    // larger is NII, sNII up to ₹10L and bNII above.
    final minimum = ipo.minLots;
    final nii = minimum + 1;
    rows = [
      rung(LotRungKind.individualMin, minimum),
      rung(LotRungKind.shniMin, nii),
      if (shniMax > nii) rung(LotRungKind.shniMax, shniMax),
      rung(LotRungKind.bhniMin, shniMax + 1 > nii ? shniMax + 1 : nii),
    ];
  } else {
    final retailMax = under(retailCap);
    rows = [
      rung(LotRungKind.retailMin, 1),
      rung(LotRungKind.retailMax, retailMax),
      rung(LotRungKind.shniMin, retailMax + 1),
      rung(LotRungKind.shniMax, shniMax),
      rung(LotRungKind.bhniMin, shniMax + 1),
    ];
  }
  // On a very dear lot two rungs can be the same application; show it once.
  final seen = <int>{};
  return [
    for (final row in rows)
      if (row != null && seen.add(row.lots)) row,
  ];
}

enum ChanceLevel { high, good, low, veryLow }

/// The odds of a minimum application being allotted, in a category that is
/// allotted by lottery (retail, and sHNI since 2022).
///
/// Worked out from the category's subscription in shares, which gives a
/// floor on the odds, not the odds themselves: it treats every applicant as
/// bidding the minimum, and many bid more, so there are fewer applications
/// chasing the same number of lots. "At least 1 in 58" is what can be said.
final class AllotmentChance {
  const AllotmentChance({required this.level, required this.times, this.oneIn});

  final ChanceLevel level;

  /// The category's subscription the odds were read from.
  final double times;

  /// "1 in [oneIn]"; null when every valid application should get shares.
  final int? oneIn;
}

/// Odds for retail (`retail`) or sHNI (`nii_small`), or null when they are
/// unknown or no longer matter (the draw is done once the issue lists).
AllotmentChance? allotmentChance(Ipo ipo, {String category = 'retail'}) {
  if (ipo.status != IpoStatus.open &&
      ipo.status != IpoStatus.closed &&
      ipo.status != IpoStatus.allotment) {
    return null;
  }
  final row = ipo.details.categoryBook?.row(category);
  final times =
      row?.times ?? (category == 'retail' ? ipo.subscriptionRetail : null);
  if (times == null || times <= 0) return null;
  return AllotmentChance(
    times: times,
    level: times <= 1
        ? ChanceLevel.high
        : times <= 3
        ? ChanceLevel.good
        : times <= 15
        ? ChanceLevel.low
        : ChanceLevel.veryLow,
    oneIn: times <= 1 ? null : times.round().clamp(2, 1 << 30),
  );
}

/// Demand in ₹ crore for a category, at the top of the band.
double? demandCrore(Ipo ipo, CategoryRow row) {
  final bid = row.bid;
  final price = ipo.priceBandHigh;
  if (bid == null || price == null) return null;
  return bid * price / 1e7;
}

/// Applications in a category: NSE's own count when it publishes one,
/// otherwise the MOST there could be — the shares bid divided by the
/// smallest application the category accepts. Null for QIBs and when there
/// is nothing to divide.
///
/// The estimate is a ceiling, not a guess at the real number: everyone who
/// bid more than the minimum makes the true count smaller.
({int count, bool estimated})? applicationCount(Ipo ipo, CategoryRow row) {
  if (row.key == 'qib') return null;
  if (row.applications case final n? when n > 0) {
    return (count: n, estimated: false);
  }
  final lot = ipo.lotSize;
  final bid = row.bid;
  if (lot == null || lot <= 0 || bid == null || bid <= 0) return null;
  final sme = ipo.board == IpoBoard.sme;
  final price = ipo.priceBandHigh;
  final perLot = price == null || price <= 0 ? null : lot * price;
  final retailMax = perLot == null ? null : (retailCap / perLot).floor();
  final shniMax = perLot == null ? null : (shniCap / perLot).floor();
  final smeMin = ipo.minLots;
  final minLots = switch (row.key) {
    'retail' || 'employee' || 'shareholder' => sme ? smeMin : 1,
    'nii' || 'nii_small' =>
      sme ? smeMin + 1 : (retailMax == null ? null : retailMax + 1),
    'nii_big' =>
      shniMax == null ? null : math.max(shniMax + 1, sme ? smeMin + 1 : 1),
    _ => null,
  };
  if (minLots == null || minLots <= 0) return null;
  final count = bid ~/ (minLots * lot);
  return count > 0 ? (count: count, estimated: true) : null;
}
