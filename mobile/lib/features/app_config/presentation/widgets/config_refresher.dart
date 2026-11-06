import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_config_providers.dart';

/// Keeps the config fresh while the app runs.
///
/// Refreshes on every return to the foreground once the freshness window
/// has passed, and on a timer while in front, so turning maintenance on
/// reaches people who already have the app open. A freshness of zero (the
/// dev flavour) refreshes on every resume and runs no timer.
class ConfigRefresher extends ConsumerStatefulWidget {
  const ConfigRefresher({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ConfigRefresher> createState() => _ConfigRefresherState();
}

class _ConfigRefresherState extends ConsumerState<ConfigRefresher>
    with WidgetsBindingObserver {
  Timer? _timer;
  DateTime _lastRefresh = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  Duration get _freshness => ref.read(configFreshnessProvider);

  void _startTimer() {
    _timer?.cancel();
    final freshness = _freshness;
    if (freshness <= Duration.zero) return;
    _timer = Timer.periodic(freshness, (_) => _refresh());
  }

  void _refresh() {
    _lastRefresh = DateTime.now();
    unawaited(ref.read(appConfigProvider.notifier).refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (DateTime.now().difference(_lastRefresh) >= _freshness) _refresh();
        _startTimer();
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        _timer?.cancel();
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
