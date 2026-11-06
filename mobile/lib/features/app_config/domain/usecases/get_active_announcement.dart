import '../entities/app_config.dart';

/// The announcement to show now, if any.
final class GetActiveAnnouncement {
  const GetActiveAnnouncement();

  Announcement? call(
    AppConfig config,
    DateTime now, {
    required Set<String> dismissed,
  }) {
    final announcement = config.announcement;
    if (announcement == null || !announcement.isActiveAt(now)) return null;
    if (announcement.once && dismissed.contains(announcement.id)) return null;
    return announcement;
  }
}
