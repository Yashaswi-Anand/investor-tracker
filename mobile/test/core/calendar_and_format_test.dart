import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/utils/calendar_date.dart';
import 'package:investor/core/utils/formatters.dart';

void main() {
  group('CalendarDate', () {
    test('parses ISO dates and rejects impossible ones', () {
      expect(
        CalendarDate.tryParse('2026-11-02'),
        const CalendarDate(2026, 11, 2),
      );
      expect(CalendarDate.tryParse('2026-02-30'), isNull);
      expect(CalendarDate.tryParse('02/11/2026'), isNull);
      expect(CalendarDate.tryParse(null), isNull);
    });

    test('today in India turns over at IST midnight, not UTC', () {
      // 18:29 UTC is 23:59 IST; 18:30 UTC is already tomorrow in India.
      expect(
        CalendarDate.istOf(DateTime.utc(2026, 11, 7, 18, 29)),
        const CalendarDate(2026, 11, 7),
      );
      expect(
        CalendarDate.istOf(DateTime.utc(2026, 11, 7, 18, 30)),
        const CalendarDate(2026, 11, 8),
      );
    });

    test('counts calendar days across months', () {
      const from = CalendarDate(2026, 10, 30);
      expect(from.daysUntil(const CalendarDate(2026, 11, 2)), 3);
      expect(const CalendarDate(2026, 11, 2).daysUntil(from), -3);
      expect(from.addDays(3), const CalendarDate(2026, 11, 2));
    });
  });

  group('Fmt', () {
    test('uses Indian grouping', () {
      expect(Fmt.inr(225600), '₹2,25,600');
      expect(Fmt.inr(94.5), '₹94.5');
      expect(Fmt.inr(null), '—');
    });

    test('signs deltas and percentages with a real minus', () {
      expect(Fmt.delta(12), '+₹12');
      expect(Fmt.delta(-4), '−₹4');
      expect(Fmt.delta(0), isNull);
      expect(Fmt.percent(10.04), '+10.0%');
      expect(Fmt.percent(-3), '−3.0%');
    });

    test('writes subscription as a multiple', () {
      expect(Fmt.times(12.4), '12.40x');
    });

    test('marks a derived issue size as approximate', () {
      expect(Fmt.crore(428.2, exact: true), '₹428 Cr');
      expect(Fmt.crore(60.46, exact: false), '≈₹60.5 Cr');
    });

    test('prints a calendar date without shifting it', () {
      expect(Fmt.date(const CalendarDate(2026, 11, 2)), '2 Nov');
      expect(
        Fmt.date(const CalendarDate(2026, 11, 2), year: true),
        '2 Nov 2026',
      );
    });

    test('prints timestamps in IST', () {
      expect(Fmt.stamp(DateTime.utc(2026, 11, 5, 2, 41)), '5 Nov, 8:11 AM');
    });
  });
}
