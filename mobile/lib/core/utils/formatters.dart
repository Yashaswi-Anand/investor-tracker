import 'package:intl/intl.dart';

import 'calendar_date.dart';

/// Display formatting, matching the website (web/lib/format.js).
///
/// Numbers always use Indian grouping (2,25,600) and Latin digits, in the
/// Hindi UI too: that is how prices are printed on every Indian broker and
/// exchange screen, so it is what readers check them against.
abstract final class Fmt {
  static final NumberFormat _grouped = NumberFormat.decimalPattern('en_IN');
  static final NumberFormat _twoDp = NumberFormat('#,##,##0.00', 'en_IN');
  static final NumberFormat _oneDp = NumberFormat('#,##,##0.#', 'en_IN');

  static const String dash = '—';

  /// "₹2,25,600", "₹94.5", or a dash.
  static String inr(num? value) {
    if (value == null) return dash;
    return '₹${_number(value)}';
  }

  /// A plain number with Indian grouping, keeping up to two decimals.
  static String number(num? value) => value == null ? dash : _number(value);

  static String _number(num value) {
    if (value == value.roundToDouble()) return _grouped.format(value.round());
    return NumberFormat('#,##,##0.##', 'en_IN').format(value);
  }

  /// Subscription multiple: "12.40x".
  static String times(num? value) =>
      value == null ? dash : '${_twoDp.format(value)}x';

  /// "+12.5%" / "−3.0%" (a real minus sign, as on the site).
  static String percent(num? value, {bool signed = true}) {
    if (value == null) return dash;
    final body = '${value.abs().toStringAsFixed(1)}%';
    if (!signed || value == 0) return value < 0 ? '−$body' : body;
    return value > 0 ? '+$body' : '−$body';
  }

  /// "+₹12" / "−₹4", or null when flat or unknown.
  static String? delta(num? value) {
    if (value == null || value == 0) return null;
    return '${value > 0 ? '+' : '−'}₹${_number(value.abs())}';
  }

  /// "₹428 Cr" / "≈₹60.5 Cr".
  static String crore(double value, {required bool exact}) {
    final body = value >= 100
        ? _grouped.format(value.round())
        : _oneDp.format(value);
    return '${exact ? '' : '≈'}₹$body Cr';
  }

  /// "2 Nov" or "2 Nov 2026", in the reader's language.
  static String date(CalendarDate? date, {String? locale, bool year = false}) {
    if (date == null) return dash;
    final pattern = year
        ? DateFormat('d MMM y', locale)
        : DateFormat('d MMM', locale);
    return pattern.format(date.toUtcDateTime());
  }

  /// "Mon, 2 Nov": the weekday too, for a day the reader has to wait for.
  static String weekday(CalendarDate? date, {String? locale}) => date == null
      ? dash
      : DateFormat('EEE, d MMM', locale).format(date.toUtcDateTime());

  /// "5 Nov, 8:11 am" for a timestamp, in IST.
  static String stamp(DateTime? instant, {String? locale}) {
    if (instant == null) return dash;
    final ist = instant.toUtc().add(CalendarDate.istOffset);
    return DateFormat('d MMM, h:mm a', locale).format(ist);
  }
}
