import '../../../../core/utils/calendar_date.dart';

/// Where an issue is in its life. Mirrors the `status` column, which the
/// scraper derives (closing at 6 pm, listing at 10 am, IST).
enum IpoStatus {
  open,
  upcoming,
  allotment,
  closed,
  listed,
  unknown;

  static IpoStatus parse(String? raw) => IpoStatus.values.firstWhere(
    (status) => status.name == raw?.trim().toLowerCase(),
    orElse: () => IpoStatus.unknown,
  );
}

enum IpoBoard {
  mainboard,
  sme;

  /// Anything that is not SME is Mainboard, as on the site.
  static IpoBoard parse(String? raw) =>
      raw?.trim().toLowerCase() == 'sme' ? IpoBoard.sme : IpoBoard.mainboard;
}

/// The fresh issue and the offer for sale, each in crore or in shares.
final class IssueSplit {
  const IssueSplit({
    this.freshCrore,
    this.ofsCrore,
    this.freshShares,
    this.ofsShares,
  });

  final double? freshCrore;
  final double? ofsCrore;
  final double? freshShares;
  final double? ofsShares;

  bool get isEmpty =>
      freshCrore == null &&
      ofsCrore == null &&
      freshShares == null &&
      ofsShares == null;
}

/// Audited figures, newest period first, in [unit] (normally crore).
final class Financials {
  const Financials({required this.periods, required this.rows, this.unit});

  final List<String> periods;

  /// Metric key ("revenue", "profit", ...) → one value per period.
  final Map<String, List<double?>> rows;
  final String? unit;
}

/// Company detail the scraper collects, with hand-written content (the
/// `manual` column) already laid over it: manual always wins.
final class IpoDetails {
  const IpoDetails({
    this.about,
    this.sector,
    this.promoters,
    this.exchanges = const [],
    this.strengths = const [],
    this.risks = const [],
    this.issueSplit,
    this.financials,
    this.issueType,
    this.categoryBook,
    this.documents = const [],
    this.registrarContact,
    this.registrarAddress,
    this.kpis,
    this.peers = const [],
    this.prices = const [],
  });

  final String? about;
  final String? sector;
  final String? promoters;
  final List<String> exchanges;
  final List<String> strengths;
  final List<String> risks;
  final IssueSplit? issueSplit;
  final Financials? financials;
  final String? issueType;

  /// Bids per category from NSE, sNII and bNII included.
  final CategoryBook? categoryBook;

  /// The offer documents NSE published for this issue.
  final List<IpoDocument> documents;

  /// The registrar's contact line and address, as NSE prints them.
  final String? registrarContact;
  final String? registrarAddress;

  /// The issuer's KPIs and valuation, as its offer document states them.
  final Kpis? kpis;

  /// Listed peers from the RHP, the issuer itself among them as subject.
  final List<Peer> peers;

  /// Daily bars since listing, oldest first, from NSE's bhavcopy.
  final List<PriceBar> prices;

  static const IpoDetails empty = IpoDetails();
}

/// One trading day of a listed issue.
final class PriceBar {
  const PriceBar({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
  });

  final CalendarDate date;
  final double open;
  final double high;
  final double low;
  final double close;
}

/// A KPI figure: a number, or [negative] where the source says only that
/// it is below zero (a post-issue EPS on a loss, say).
final class KpiValue {
  const KpiValue(this.value) : negative = false;
  const KpiValue.negative() : value = null, negative = true;

  final double? value;
  final bool negative;

  bool get isBelowZero => negative || (value != null && value! < 0);
}

enum KpiUnit { percent, times }

final class KpiRow {
  const KpiRow({required this.key, required this.unit, required this.values});

  /// roe, roce, ronw, debt_equity, pat_margin, ebitda_margin, price_to_book.
  final String key;
  final KpiUnit unit;

  /// One per period, null where the issuer left it blank.
  final List<KpiValue?> values;
}

final class Kpis {
  const Kpis({
    this.periods = const [],
    this.rows = const [],
    this.eps,
    this.pe,
    this.promoterHolding,
    this.marketCapCrore,
  });

  final List<String> periods;
  final List<KpiRow> rows;

  /// Pre-issue and post-issue, in that order; either may be null.
  final (KpiValue?, KpiValue?)? eps;
  final (KpiValue?, KpiValue?)? pe;
  final (KpiValue?, KpiValue?)? promoterHolding;
  final double? marketCapCrore;

  bool get hasValuation =>
      eps != null ||
      pe != null ||
      promoterHolding != null ||
      marketCapCrore != null;
}

final class Peer {
  const Peer({
    required this.name,
    this.subject = false,
    this.basis,
    this.epsBasic,
    this.nav,
    this.pe,
    this.ronw,
  });

  final String name;

  /// True for the company that is issuing.
  final bool subject;

  /// Consolidated, Standalone or Restated.
  final String? basis;
  final double? epsBasic;
  final double? nav;
  final double? pe;
  final double? ronw;
}

/// One investor category's bids, from NSE (scraper/sources/nse.py
/// parse_book). Any figure may be missing: NSE publishes applications only
/// for its own book, and reservations only in a table that can lag.
final class CategoryRow {
  const CategoryRow({
    required this.key,
    this.offered,
    this.bid,
    this.applications,
    this.times,
  });

  /// qib, nii, nii_big, nii_small, retail, employee, shareholder.
  final String key;
  final int? offered;
  final int? bid;
  final int? applications;
  final double? times;

  /// sNII and bNII sit inside NII.
  bool get nested => key.startsWith('nii_');
}

final class CategoryBook {
  const CategoryBook({required this.rows, this.at, this.allExchanges = false});

  final List<CategoryRow> rows;

  /// When NSE last wrote it, as NSE prints it ("15-Dec-2026 13:20:31 IST").
  final String? at;

  /// True for the combined NSE+BSE book, false for NSE's own.
  final bool allExchanges;

  CategoryRow? row(String key) {
    for (final r in rows) {
      if (r.key == key) return r;
    }
    return null;
  }
}

/// Offer documents, in reading order. The website's /api/doc route opens
/// each as a PDF (NSE serves them zipped, which most phones cannot open).
enum IpoDocumentKind {
  rhp('rhp_url'),
  ratios('ratios_url'),
  anchor('anchor_url'),
  forms('forms_url');

  const IpoDocumentKind(this.field);

  /// The details key holding NSE's archive URL.
  final String field;
}

final class IpoDocument {
  const IpoDocument(this.kind);

  final IpoDocumentKind kind;
}

/// One IPO, as the database stores it, plus the figures derived from it.
final class Ipo {
  const Ipo({
    required this.slug,
    required this.name,
    this.shortName,
    this.board = IpoBoard.mainboard,
    this.status = IpoStatus.unknown,
    this.symbol,
    this.priceBandLow,
    this.priceBandHigh,
    this.lotSize,
    this.storedMinInvestment,
    this.issueSizeText,
    this.issueSizeShares,
    this.faceValue,
    this.gmp,
    this.gmpUpdatedAt,
    this.openDate,
    this.closeDate,
    this.allotmentDate,
    this.refundDate,
    this.dematDate,
    this.listingDate,
    this.registrar,
    this.registrarUrl,
    this.leadManagers = const [],
    this.subscriptionQib,
    this.subscriptionNii,
    this.subscriptionRetail,
    this.subscriptionEmployee,
    this.subscriptionTotal,
    this.listingPrice,
    this.listingGainPct,
    this.locked = const {},
    this.updatedAt,
    this.details = IpoDetails.empty,
  });

  /// SME issues cannot be applied for one lot at a time; the smallest
  /// order is two. Kept in step with web/lib/format.js and scraper/util.py.
  static const int minLotsSme = 2;

  final String slug;
  final String name;
  final String? shortName;
  final IpoBoard board;
  final IpoStatus status;
  final String? symbol;
  final double? priceBandLow;
  final double? priceBandHigh;
  final int? lotSize;

  /// The column as stored. Read through [minInvestment], which recomputes
  /// it unless a person has locked it.
  final double? storedMinInvestment;
  final String? issueSizeText;
  final int? issueSizeShares;
  final double? faceValue;
  final double? gmp;
  final DateTime? gmpUpdatedAt;
  final CalendarDate? openDate;
  final CalendarDate? closeDate;
  final CalendarDate? allotmentDate;
  final CalendarDate? refundDate;
  final CalendarDate? dematDate;
  final CalendarDate? listingDate;
  final String? registrar;
  final String? registrarUrl;
  final List<String> leadManagers;
  final double? subscriptionQib;
  final double? subscriptionNii;
  final double? subscriptionRetail;
  final double? subscriptionEmployee;
  final double? subscriptionTotal;
  final double? listingPrice;
  final double? listingGainPct;

  /// Columns a person has checked by hand; derived values never override
  /// them.
  final Set<String> locked;
  final DateTime? updatedAt;
  final IpoDetails details;

  String get displayName => shortName ?? name;

  int get minLots => board == IpoBoard.sme ? minLotsSme : 1;

  /// The smallest order, at the top of the band. Recomputed rather than
  /// read, because rows that left NSE's set stopped being re-derived and
  /// kept stale values — unless locked, which is a person saying "checked".
  double? get minInvestment {
    if (locked.contains('min_investment')) return storedMinInvestment;
    final lot = lotSize;
    final high = priceBandHigh;
    if (lot == null || lot == 0 || high == null || high == 0) {
      return storedMinInvestment;
    }
    return (lot * high * minLots).roundToDouble();
  }

  /// Shares bought by the minimum order.
  int? get minShares => lotSize == null ? null : lotSize! * minLots;

  /// Top of the band plus GMP — always derived, so it can never contradict
  /// the two numbers it is made of.
  double? get estimatedListing {
    if (gmp == null || priceBandHigh == null || priceBandHigh == 0) return null;
    return ((priceBandHigh! + gmp!) * 100).round() / 100;
  }

  /// GMP as a percentage of the top of the band.
  double? get gmpPercent {
    if (gmp == null || priceBandHigh == null || priceBandHigh == 0) return null;
    return gmp! / priceBandHigh! * 100;
  }

  bool get hasSubscription => [
    subscriptionQib,
    subscriptionNii,
    subscriptionRetail,
    subscriptionEmployee,
    subscriptionTotal,
  ].any((value) => value != null);

  /// Issue size in crore, and whether it is exact or derived.
  ///
  /// Fresh issue plus offer for sale when the scraper split them; else the
  /// issuer's own wording; else shares × cap price, which is approximate.
  ({double value, bool exact})? get issueSizeCrore {
    final split = details.issueSplit;
    if (split != null && !split.isEmpty) {
      ({double value, bool exact})? half(double? crore, double? shares) {
        if (crore != null) return (value: crore, exact: true);
        final price = priceBandHigh;
        if (shares != null && price != null && price > 0) {
          return (value: shares * price / 1e7, exact: false);
        }
        return null;
      }

      final parts = [
        ?half(split.freshCrore, split.freshShares),
        ?half(split.ofsCrore, split.ofsShares),
      ];
      if (parts.isNotEmpty) {
        final total = parts.fold<double>(0, (sum, part) => sum + part.value);
        if (total > 0) {
          return (value: total, exact: parts.every((part) => part.exact));
        }
      }
    }

    final match = RegExp(
      r'([\d,]+(?:\.\d+)?)\s*(million|billion|crore|lakh)',
      caseSensitive: false,
    ).firstMatch(issueSizeText ?? '');
    if (match != null) {
      final amount = double.tryParse(match[1]!.replaceAll(',', ''));
      if (amount != null) {
        final crore = switch (match[2]!.toLowerCase()) {
          'crore' => amount,
          'million' => amount / 10,
          'billion' => amount * 100,
          _ => amount / 100,
        };
        if (crore > 0) return (value: crore, exact: true);
      }
    }

    final shares = issueSizeShares;
    final price = priceBandHigh;
    if (shares != null && price != null && shares > 0 && price > 0) {
      return (value: shares * price / 1e7, exact: false);
    }
    return null;
  }

  /// The date the countdown counts to: open for an upcoming issue, close
  /// for an open one, listing for one that has closed.
  CalendarDate? get nextMilestone => switch (status) {
    IpoStatus.upcoming => openDate,
    IpoStatus.open => closeDate,
    IpoStatus.closed => listingDate,
    _ => null,
  };

  /// Days until [nextMilestone]; null if there is none or it has passed
  /// (the scraper has not caught up, and "-2 days" would be worse than
  /// nothing).
  int? daysToMilestone(CalendarDate today) {
    final date = nextMilestone;
    if (date == null) return null;
    final days = today.daysUntil(date);
    return days < 0 ? null : days;
  }

  /// Every date of the issue that falls in [from]..[to].
  bool happensBetween(CalendarDate from, CalendarDate to) {
    final dates = [?openDate, ?closeDate, ?listingDate];
    if (dates.isEmpty) return true;
    return dates.any((date) => !date.isBefore(from) && !date.isAfter(to));
  }
}

/// One GMP reading.
final class GmpPoint {
  const GmpPoint({required this.gmp, required this.recordedAt});

  final double gmp;
  final DateTime recordedAt;
}

/// One GMP reading for some IPO, from the cross-IPO snapshot feed.
final class GmpSnapshot {
  const GmpSnapshot({
    required this.slug,
    required this.gmp,
    required this.recordedAt,
  });

  final String slug;
  final double gmp;
  final DateTime recordedAt;
}

/// One subscription reading.
final class SubscriptionPoint {
  const SubscriptionPoint({
    required this.recordedAt,
    this.qib,
    this.nii,
    this.retail,
    this.total,
  });

  final DateTime recordedAt;
  final double? qib;
  final double? nii;
  final double? retail;
  final double? total;
}
