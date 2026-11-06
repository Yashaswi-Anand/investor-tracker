import '../../../../core/utils/calendar_date.dart';
import '../entities/ipo.dart';

/// One day's GMP: the last reading of that IST day.
final class DailyGmp {
  const DailyGmp({
    required this.date,
    required this.gmp,
    required this.recordedAt,
  });

  final CalendarDate date;
  final double gmp;
  final DateTime recordedAt;
}

/// The scraper writes a reading every half hour; readers follow the
/// day-over-day movement. This keeps the last reading of each IST day,
/// oldest day first — what the chart, the table and the deltas use.
List<DailyGmp> dailyGmpSeries(Iterable<GmpPoint> points) {
  final byDay = <CalendarDate, GmpPoint>{};
  for (final point in points) {
    final day = CalendarDate.istOf(point.recordedAt);
    final existing = byDay[day];
    if (existing == null || point.recordedAt.isAfter(existing.recordedAt)) {
      byDay[day] = point;
    }
  }
  final days = byDay.keys.toList()..sort();
  return [
    for (final day in days)
      DailyGmp(
        date: day,
        gmp: byDay[day]!.gmp,
        recordedAt: byDay[day]!.recordedAt,
      ),
  ];
}

/// How an IPO's GMP has moved recently, for the list.
final class GmpTrend {
  const GmpTrend({required this.spark, this.delta});

  /// Today's last reading minus yesterday's last; null with one day only.
  final double? delta;

  /// Recent readings, oldest first, thinned to a sparkline's worth.
  final List<double> spark;
}

/// Trends for every IPO from one cross-IPO snapshot query.
Map<String, GmpTrend> gmpTrends(
  Iterable<GmpSnapshot> snapshots, {
  int maxSparkPoints = 36,
}) {
  final bySlug = <String, List<GmpSnapshot>>{};
  for (final snapshot in snapshots) {
    (bySlug[snapshot.slug] ??= []).add(snapshot);
  }
  return {
    for (final MapEntry(key: slug, value: rows) in bySlug.entries)
      slug: _trend(rows, maxSparkPoints),
  };
}

GmpTrend _trend(List<GmpSnapshot> rows, int maxPoints) {
  rows.sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  final days = dailyGmpSeries([
    for (final row in rows) GmpPoint(gmp: row.gmp, recordedAt: row.recordedAt),
  ]);
  final delta = days.length > 1
      ? ((days.last.gmp - days[days.length - 2].gmp) * 100).round() / 100
      : null;
  final step = (rows.length / maxPoints).ceil().clamp(1, rows.length);
  final spark = [
    for (var i = 0; i < rows.length; i++)
      if (i % step == 0 || i == rows.length - 1) rows[i].gmp,
  ];
  return GmpTrend(delta: delta, spark: spark);
}

/// The headline numbers for the home screen.
final class MarketSummary {
  const MarketSummary({
    required this.open,
    required this.upcoming,
    this.topMainboard,
    this.topSme,
  });

  final List<Ipo> open;
  final List<Ipo> upcoming;

  /// The open or upcoming issue with the highest GMP as a percentage of
  /// its price, per board.
  final Ipo? topMainboard;
  final Ipo? topSme;

  static MarketSummary of(List<Ipo> sorted) {
    Ipo? best(IpoBoard board) {
      Ipo? top;
      for (final ipo in sorted) {
        if (ipo.board != board) continue;
        if (ipo.status != IpoStatus.open && ipo.status != IpoStatus.upcoming) {
          continue;
        }
        final pct = ipo.gmpPercent;
        if (pct == null) continue;
        if (top == null || pct > top.gmpPercent!) top = ipo;
      }
      return top;
    }

    return MarketSummary(
      open: [
        for (final ipo in sorted)
          if (ipo.status == IpoStatus.open) ipo,
      ],
      upcoming: [
        for (final ipo in sorted)
          if (ipo.status == IpoStatus.upcoming) ipo,
      ],
      topMainboard: best(IpoBoard.mainboard),
      topSme: best(IpoBoard.sme),
    );
  }
}
