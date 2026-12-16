import '../../../../core/utils/calendar_date.dart';
import '../../domain/entities/ipo.dart';
import 'ipo_model.dart';

extension IpoModelMapper on IpoModel {
  Ipo toEntity() => Ipo(
    slug: slug,
    name: name.trim(),
    shortName: _text(shortName),
    board: IpoBoard.parse(board),
    status: IpoStatus.parse(status),
    symbol: _text(symbol),
    priceBandLow: priceBandLow,
    priceBandHigh: priceBandHigh,
    lotSize: lotSize,
    storedMinInvestment: minInvestment,
    issueSizeText: _text(issueSize),
    issueSizeShares: issueSizeShares,
    faceValue: faceValue,
    gmp: gmp,
    gmpUpdatedAt: _instant(gmpUpdatedAt),
    openDate: CalendarDate.tryParse(openDate),
    closeDate: CalendarDate.tryParse(closeDate),
    allotmentDate: CalendarDate.tryParse(allotmentDate),
    refundDate: CalendarDate.tryParse(refundDate),
    dematDate: CalendarDate.tryParse(dematDate),
    listingDate: CalendarDate.tryParse(listingDate),
    registrar: _text(registrar),
    registrarUrl: _webUrl(registrarUrl),
    leadManagers: leadManagers,
    subscriptionQib: subscriptionQib,
    subscriptionNii: subscriptionNii,
    subscriptionRetail: subscriptionRetail,
    subscriptionEmployee: subscriptionEmp,
    subscriptionTotal: subscriptionTotal,
    listingPrice: listingPrice,
    listingGainPct: listingGainPct,
    locked: locked.toSet(),
    updatedAt: _instant(updatedAt),
    details: _details(details, manual),
  );
}

extension GmpRowMapper on GmpRowModel {
  GmpPoint? toPoint() {
    final at = _instant(recordedAt);
    final value = gmp;
    return at == null || value == null
        ? null
        : GmpPoint(gmp: value, recordedAt: at);
  }

  GmpSnapshot? toSnapshot() {
    final at = _instant(recordedAt);
    final value = gmp;
    final id = slug;
    return at == null || value == null || id == null
        ? null
        : GmpSnapshot(slug: id, gmp: value, recordedAt: at);
  }
}

extension SubscriptionRowMapper on SubscriptionRowModel {
  SubscriptionPoint? toPoint() {
    final at = _instant(recordedAt);
    if (at == null) return null;
    return SubscriptionPoint(
      recordedAt: at,
      qib: qib,
      nii: nii,
      retail: retail,
      total: total,
    );
  }
}

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String? _webUrl(String? value) {
  final uri = Uri.tryParse(value?.trim() ?? '');
  return uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty
      ? uri.toString()
      : null;
}

DateTime? _instant(String? value) =>
    value == null ? null : DateTime.tryParse(value)?.toUtc();

/// Backslashes the scraper copied from the source's escaping: rows saved
/// before it learnt to drop them end every bullet with a backslash pair, and
/// some carry a written-out newline ("\\n Strong R&D. \\n"), whose letter
/// would otherwise be left behind as a stray "n" at each end.
final _strayBackslashes = RegExp(r'\\+[nrt]?');
final _spaces = RegExp(r'\s{2,}');

String? _prose(Object? value) {
  final text = _text(value);
  if (text == null) return null;
  return _text(
    text.replaceAll(_strayBackslashes, ' ').replaceAll(_spaces, ' '),
  );
}

/// Hand-written content wins over scraped, field by field.
IpoDetails _details(Map<String, dynamic> scraped, Map<String, dynamic> manual) {
  List<String> list(String key) {
    final own = readStringList(manual[key]);
    return [
      for (final item in own.isNotEmpty ? own : readStringList(scraped[key]))
        ?_prose(item),
    ];
  }

  String? text(String key) => _prose(manual[key]) ?? _prose(scraped[key]);

  return IpoDetails(
    about: text('about'),
    sector: text('sector'),
    promoters: text('promoters'),
    exchanges: readStringList(scraped['exchanges']),
    strengths: list('strengths'),
    risks: list('risks'),
    issueSplit: _split(scraped['issue_split']),
    financials: _financials(scraped['financials']),
    issueType: _text(scraped['issue_type']),
    categoryBook: _book(scraped['category_bids']),
    documents: [
      for (final kind in IpoDocumentKind.values)
        if (scraped[kind.field] case final String url
            when url.startsWith('http'))
          IpoDocument(kind),
    ],
    registrarContact: _text(scraped['registrar_contact']),
    registrarAddress: _text(scraped['registrar_address']),
    kpis: _kpis(scraped['kpis']),
    peers: _peers(scraped['peers']),
    prices: _prices(scraped['prices']),
  );
}

/// Stored daily bars ({d, o, h, l, c}); a bar missing its date or close
/// is dropped, and a missing open/high/low falls back to the close.
List<PriceBar> _prices(Object? raw) {
  if (raw is! List<Object?>) return const [];
  final bars = <PriceBar>[
    for (final item in raw)
      if (item is Map<String, dynamic>)
        if ((CalendarDate.tryParse(item['d']), readDouble(item['c'])) case (
          final CalendarDate date,
          final double close,
        ) when close > 0)
          PriceBar(
            date: date,
            open: readDouble(item['o']) ?? close,
            high: readDouble(item['h']) ?? close,
            low: readDouble(item['l']) ?? close,
            close: close,
          ),
  ]..sort((a, b) => a.date.compareTo(b.date));
  return bars;
}

KpiValue? _kpiValue(Object? raw) {
  if (raw == 'negative') return const KpiValue.negative();
  final n = readDouble(raw);
  return n == null ? null : KpiValue(n);
}

(KpiValue?, KpiValue?)? _pair(Object? raw) {
  if (raw is! List<Object?> || raw.isEmpty) return null;
  final pre = _kpiValue(raw[0]);
  final post = raw.length > 1 ? _kpiValue(raw[1]) : null;
  return pre == null && post == null ? null : (pre, post);
}

Kpis? _kpis(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final periods = readStringList(raw['periods']);
  final rows = [
    if (raw['rows'] case final List<Object?> list)
      for (final row in list)
        if (row is Map<String, dynamic> && row['key'] is String)
          KpiRow(
            key: row['key'] as String,
            unit: row['unit'] == 'x' ? KpiUnit.times : KpiUnit.percent,
            values: [
              for (var i = 0; i < periods.length; i++)
                if (row['values'] case final List<Object?> values
                    when i < values.length)
                  _kpiValue(values[i])
                else
                  null,
            ],
          ),
  ].where((row) => row.values.any((v) => v != null)).toList();
  final valuation = raw['valuation'] is Map<String, dynamic>
      ? raw['valuation'] as Map<String, dynamic>
      : const <String, dynamic>{};
  final kpis = Kpis(
    periods: periods,
    rows: rows,
    eps: _pair(valuation['eps']),
    pe: _pair(valuation['pe']),
    promoterHolding: _pair(valuation['promoter_holding']),
    marketCapCrore: readDouble(valuation['market_cap_cr']),
  );
  return rows.isEmpty && !kpis.hasValuation ? null : kpis;
}

List<Peer> _peers(Object? raw) {
  if (raw is! List<Object?>) return const [];
  final peers = [
    for (final peer in raw)
      if (peer is Map<String, dynamic>)
        if (_text(peer['name']) case final name?)
          Peer(
            name: name,
            subject: peer['subject'] == true,
            basis: _text(peer['basis']),
            epsBasic: readDouble(peer['eps_basic']),
            nav: readDouble(peer['nav']),
            pe: readDouble(peer['pe']),
            ronw: readDouble(peer['ronw']),
          ),
  ];
  // A comparison needs something to compare against.
  return peers.any((p) => !p.subject) ? peers : const [];
}

CategoryBook? _book(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final rows = raw['rows'];
  if (rows is! List<Object?>) return null;
  int? count(Object? value) {
    final n = readDouble(value);
    return n == null || n <= 0 ? null : n.round();
  }

  final parsed = [
    for (final row in rows)
      if (row is Map<String, dynamic> && row['key'] is String)
        CategoryRow(
          key: row['key'] as String,
          offered: count(row['offered']),
          bid: count(row['bid']),
          applications: count(row['applications']),
          times: readDouble(row['times']),
        ),
  ];
  if (parsed.isEmpty) return null;
  return CategoryBook(
    rows: parsed,
    at: _text(raw['at']),
    allExchanges: raw['scope'] == 'all',
  );
}

IssueSplit? _split(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final split = IssueSplit(
    freshCrore: readDouble(raw['fresh_cr']),
    ofsCrore: readDouble(raw['ofs_cr']),
    freshShares: readDouble(raw['fresh_shares']),
    ofsShares: readDouble(raw['ofs_shares']),
  );
  return split.isEmpty ? null : split;
}

Financials? _financials(Object? raw) {
  if (raw is! Map<String, dynamic>) return null;
  final periods = readStringList(raw['periods']);
  final rows = raw['rows'];
  if (periods.isEmpty || rows is! Map<String, dynamic>) return null;
  final parsed = <String, List<double?>>{};
  for (final MapEntry(:key, :value) in rows.entries) {
    if (value is! List<Object?>) continue;
    // Padded to the period count, so a short row can never put a figure
    // under the wrong year.
    final series = [
      for (var i = 0; i < periods.length; i++)
        i < value.length ? readDouble(value[i]) : null,
    ];
    if (series.any((v) => v != null)) parsed[key] = series;
  }
  if (parsed.isEmpty) return null;
  return Financials(periods: periods, rows: parsed, unit: _text(raw['unit']));
}
