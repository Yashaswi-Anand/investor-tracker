import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/play_update.dart';
import '../providers/play_update_providers.dart';

/// Runs Google Play's in-app updates alongside the config's update gate.
///
/// Starts the first check (by listening to [playUpdateProvider]), asks
/// again on returns to the foreground at most every few hours, and once a
/// background download is ready offers a restart in a snack bar that does
/// not get in the way. Does nothing at all where Play is not available.
class PlayUpdateWatcher extends ConsumerStatefulWidget {
  const PlayUpdateWatcher({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PlayUpdateWatcher> createState() => _PlayUpdateWatcherState();
}

class _PlayUpdateWatcherState extends ConsumerState<PlayUpdateWatcher>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(playUpdateProvider.notifier).checkIfDue());
    }
  }

  void _offerRestart() {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final l10n = AppLocalizations.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.playUpdateReady),
          // Stays until acted on or swiped away: a timed-out offer would
          // only come back at the next check, hours later. No close icon:
          // its tooltip needs an Overlay, and the splash, force-update and
          // maintenance pages sit above the Navigator, where there is none.
          persist: true,
          action: SnackBarAction(
            label: l10n.playUpdateRestart,
            onPressed: () =>
                unawaited(ref.read(playUpdateProvider.notifier).install()),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(playUpdateProvider, (previous, next) {
      if (next == PlayUpdatePhase.readyToInstall &&
          previous != PlayUpdatePhase.readyToInstall) {
        _offerRestart();
      }
    });
    return widget.child;
  }
}
