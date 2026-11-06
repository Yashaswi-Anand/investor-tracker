import '../../../../core/utils/app_version.dart';
import 'update_policy.dart';

/// Whether the app may be used right now, and if not, why.
sealed class AppStatus {
  const AppStatus();
}

/// Nothing in the way.
final class AppStatusOk extends AppStatus {
  const AppStatusOk();
}

/// Switched off by the server.
final class AppStatusMaintenance extends AppStatus {
  const AppStatusMaintenance(this.info);

  final MaintenanceInfo info;
}

/// This version is below the minimum and must be updated to continue.
final class AppStatusForceUpdate extends AppStatus {
  const AppStatusForceUpdate(this.policy);

  final UpdatePolicy policy;
}

/// A newer version exists; the reader may update now or later.
final class AppStatusSoftUpdate extends AppStatus {
  const AppStatusSoftUpdate(this.policy, this.latest);

  final UpdatePolicy policy;
  final AppVersion latest;
}
