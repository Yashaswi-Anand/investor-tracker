import '../entities/app_config.dart';

/// The banners to show right now, most important first.
///
/// Scheduling lives here rather than on the server, so a Diwali banner can
/// be published a week early and still appear at midnight on the day — the
/// app re-runs this every minute.
final class GetActiveBanners {
  const GetActiveBanners();

  List<AppBanner> call(AppConfig config, DateTime now) {
    final active = [
      for (final banner in config.banners)
        if (banner.isActiveAt(now)) banner,
    ]..sort(_byPriorityThenId);
    return List.unmodifiable(active);
  }

  /// Ties broken by id so the order cannot shuffle between refreshes.
  static int _byPriorityThenId(AppBanner a, AppBanner b) {
    final byPriority = a.priority.compareTo(b.priority);
    return byPriority != 0 ? byPriority : a.id.compareTo(b.id);
  }
}
