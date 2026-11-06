import '../../../../core/utils/time_window.dart';

/// A one-off message shown as a dialog: a holiday, an outage, a new feature.
final class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.message,
    this.ctaLabel,
    this.deepLink,
    this.start,
    this.end,
    this.once = true,
  });

  /// Change the id to show an edited announcement again to people who
  /// already closed the old one.
  final String id;
  final String title;
  final String message;
  final String? ctaLabel;
  final String? deepLink;
  final DateTime? start;
  final DateTime? end;

  /// Shown once per install. False shows it on every launch inside the
  /// window — for an outage notice, not a marketing message.
  final bool once;

  bool isActiveAt(DateTime now) => isWithinWindow(now, start: start, end: end);
}
