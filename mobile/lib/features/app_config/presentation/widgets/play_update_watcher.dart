import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/brand_colors.dart';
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
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // The bar is only a carrier: the card inside draws itself, so
          // no dark ground and no default shadow around it.
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          // Stays until acted on or swiped away: a timed-out offer would
          // only come back at the next check, hours later. No close icon:
          // its tooltip needs an Overlay, and the splash, force-update and
          // maintenance pages sit above the Navigator, where there is none.
          persist: true,
          content: _UpdateReadyCard(
            onRestart: () {
              messenger.hideCurrentSnackBar();
              unawaited(ref.read(playUpdateProvider.notifier).install());
            },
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

/// "Update ready": the brand's teal card with a green tick, what to do,
/// and a white Restart pill.
class _UpdateReadyCard extends StatelessWidget {
  const _UpdateReadyCard({required this.onRestart});

  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final market = MarketColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: BrandColors.heroGround,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: BrandColors.heroGround.first.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: market.up,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.playUpdateReady,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.playUpdateReadyMessage,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: BrandColors.primary,
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: onRestart,
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: Text(l10n.playUpdateRestart),
            ),
          ],
        ),
      ),
    );
  }
}
