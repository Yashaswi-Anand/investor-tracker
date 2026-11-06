import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/providers/core_providers.dart';
import '../providers/app_config_providers.dart';

/// Applies the launcher icon the active theme asks for.
///
/// The timing differs per platform (see `LauncherIconService`): Android
/// switches when the app leaves the screen, iOS while it is on screen —
/// because iOS shows an alert for the change, and applies it only once
/// per icon, which is why the last applied icon is remembered.
class LauncherIconSync extends ConsumerStatefulWidget {
  const LauncherIconSync({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LauncherIconSync> createState() => _LauncherIconSyncState();
}

class _LauncherIconSyncState extends ConsumerState<LauncherIconSync>
    with WidgetsBindingObserver {
  bool _busy = false;

  bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_isIos) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isIos && state == AppLifecycleState.resumed) _sync();
    if (!_isIos && state == AppLifecycleState.paused) _sync();
  }

  void _sync() {
    if (_busy || !mounted) return;
    _busy = true;
    unawaited(_apply().whenComplete(() => _busy = false));
  }

  Future<void> _apply() async {
    final wanted = ref.read(activeThemeProvider).launcherIcon;
    final prefs = ref.read(sharedPreferencesProvider);
    final service = ref.read(launcherIconServiceProvider);

    if (prefs.getString(StorageKeys.launcherIconApplied) == wanted) return;
    if (!await service.isSupported()) return;
    if (await service.current() == wanted) {
      await prefs.setString(StorageKeys.launcherIconApplied, wanted);
      return;
    }
    if (await service.apply(wanted)) {
      await prefs.setString(StorageKeys.launcherIconApplied, wanted);
    }
  }

  @override
  Widget build(BuildContext context) {
    // A festival starting while the app is open on iOS: apply now rather
    // than at the next launch.
    ref.listen(activeThemeProvider.select((t) => t.launcherIcon), (_, _) {
      if (_isIos) _sync();
    });
    return widget.child;
  }
}
