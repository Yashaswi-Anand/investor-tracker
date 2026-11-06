import '../../../../core/utils/app_version.dart';
import '../entities/app_config.dart';
import '../entities/app_status.dart';

/// Decides whether the app may run, in order of severity.
///
/// Maintenance outranks a forced update: there is no point sending someone
/// to the store to update into an app that is switched off. An unreadable
/// version on either side never blocks — a malformed `min_app_version` in
/// the admin panel must not lock every user out.
final class CheckAppStatus {
  const CheckAppStatus();

  AppStatus call(AppConfig config, {required AppVersion? current}) {
    if (config.maintenance.enabled) {
      return AppStatusMaintenance(config.maintenance);
    }
    if (current == null) return const AppStatusOk();

    final minimum = config.update.minVersion;
    if (minimum != null && current < minimum) {
      return AppStatusForceUpdate(config.update);
    }
    final latest = config.update.latestVersion;
    if (latest != null && current < latest) {
      return AppStatusSoftUpdate(config.update, latest);
    }
    return const AppStatusOk();
  }
}
