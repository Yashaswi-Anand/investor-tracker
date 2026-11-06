import '../../../../core/utils/app_version.dart';

/// Which app versions may run, and where to get a newer one.
final class UpdatePolicy {
  const UpdatePolicy({
    this.minVersion,
    this.latestVersion,
    this.androidStoreUrl,
    this.iosStoreUrl,
  });

  /// Older than this is blocked until updated.
  final AppVersion? minVersion;

  /// Older than this is offered an update it can decline.
  final AppVersion? latestVersion;
  final String? androidStoreUrl;
  final String? iosStoreUrl;
}

/// Whether the app is switched off for maintenance, and what to say.
final class MaintenanceInfo {
  const MaintenanceInfo({this.enabled = false, this.title, this.message});

  final bool enabled;

  /// Overrides the bundled wording when set.
  final String? title;
  final String? message;
}
