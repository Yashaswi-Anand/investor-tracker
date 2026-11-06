import '../../../../core/utils/time_window.dart';

/// A promotional banner for the home carousel, shown only inside its window.
final class AppBanner {
  const AppBanner({
    required this.id,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    this.deepLink,
    this.priority = 100,
    this.start,
    this.end,
  });

  final String id;
  final String imageUrl;

  /// Drawn over the image by the app, not baked into it, so it is
  /// translatable, readable by screen readers, and sharp at any size.
  final String title;
  final String? subtitle;

  /// An app path ("/allotment") or a full URL.
  final String? deepLink;

  /// Lower comes first.
  final int priority;
  final DateTime? start;
  final DateTime? end;

  bool isActiveAt(DateTime now) => isWithinWindow(now, start: start, end: end);

  @override
  bool operator ==(Object other) =>
      other is AppBanner &&
      other.id == id &&
      other.imageUrl == imageUrl &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.deepLink == deepLink &&
      other.priority == priority &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(
    id,
    imageUrl,
    title,
    subtitle,
    deepLink,
    priority,
    start,
    end,
  );
}
