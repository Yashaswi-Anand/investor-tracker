/// A date with no time and no zone: "the issue opens on 2 Nov".
///
/// IPO milestones are calendar dates, and a `DateTime` would attach a zone
/// to them: "2026-11-02" parsed by `DateTime.parse` is local midnight, which
/// prints as 1 Nov on a phone set west of UTC. Keeping year, month and day
/// alone means the date reads the same on every device.
final class CalendarDate implements Comparable<CalendarDate> {
  const CalendarDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  /// India Standard Time is UTC+5:30 all year; there is no daylight saving.
  static const Duration istOffset = Duration(hours: 5, minutes: 30);

  /// "YYYY-MM-DD", or null for anything else (including impossible dates).
  static CalendarDate? tryParse(Object? raw) {
    if (raw is! String) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(raw.trim());
    if (match == null) return null;
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final check = DateTime.utc(year, month, day);
    if (check.month != month || check.day != day) return null;
    return CalendarDate(year, month, day);
  }

  /// The calendar date in India at [instant].
  ///
  /// The market runs on IST, so "today" means today in Mumbai wherever the
  /// phone is — otherwise the day's milestones would stay unmarked for the
  /// first five and a half hours of every Indian day on a UTC clock.
  factory CalendarDate.istOf(DateTime instant) {
    final ist = instant.toUtc().add(istOffset);
    return CalendarDate(ist.year, ist.month, ist.day);
  }

  DateTime get _utc => DateTime.utc(year, month, day);

  /// Whole days from this date to [other]; negative if [other] is earlier.
  int daysUntil(CalendarDate other) =>
      other._utc.difference(_utc).inHours ~/ 24;

  CalendarDate addDays(int days) {
    final shifted = _utc.add(Duration(days: days));
    return CalendarDate(shifted.year, shifted.month, shifted.day);
  }

  /// Midnight UTC on this date, for formatting with `DateFormat` in UTC.
  DateTime toUtcDateTime() => _utc;

  bool isBefore(CalendarDate other) => compareTo(other) < 0;
  bool isAfter(CalendarDate other) => compareTo(other) > 0;

  @override
  int compareTo(CalendarDate other) => year != other.year
      ? year.compareTo(other.year)
      : month != other.month
      ? month.compareTo(other.month)
      : day.compareTo(other.day);

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}
