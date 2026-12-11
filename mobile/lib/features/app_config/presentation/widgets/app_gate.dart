import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/settings_providers.dart';
import '../../domain/entities/app_status.dart';
import '../pages/status_pages.dart';
import '../providers/app_config_providers.dart';
import 'config_refresher.dart';
import 'launcher_icon_sync.dart';
import 'play_update_watcher.dart';

/// Sits above the router and decides whether the app may be used at all.
///
/// Maintenance and forced update replace every screen, including any a
/// deep link opened, because they are installed in `MaterialApp.builder`
/// rather than as routes — there is no back gesture out of them.
class AppGate extends ConsumerWidget {
  const AppGate({required this.child, super.key});

  /// The router's output.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The splash stays until the config is read AND a short minimum has
    // passed, so a cold start shows the brand instead of a flash of it.
    final loaded =
        ref.watch(appConfigProvider.select((c) => c.hasValue)) &&
        ref.watch(splashElapsedProvider);
    final status = ref.watch(appStatusProvider);

    final Widget body;
    if (!loaded) {
      body = const SplashView();
    } else {
      body = switch (status) {
        AppStatusMaintenance(:final info) => MaintenancePage(info: info),
        AppStatusForceUpdate(:final policy) => ForceUpdatePage(policy: policy),
        AppStatusOk() || AppStatusSoftUpdate() => child,
      };
    }

    return ConfigRefresher(
      child: PlayUpdateWatcher(
        child: LauncherIconSync(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: KeyedSubtree(key: ValueKey(body.runtimeType), child: body),
          ),
        ),
      ),
    );
  }
}
