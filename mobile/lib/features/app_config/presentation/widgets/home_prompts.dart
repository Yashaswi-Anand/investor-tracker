import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/router/deep_link_handler.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/app_config.dart';
import '../../domain/entities/app_status.dart';
import '../pages/status_pages.dart';
import '../providers/app_config_providers.dart';
import '../providers/play_update_providers.dart';

/// Shows the server's dialogs over the home screen, one at a time.
///
/// A pending soft update goes first, then the announcement. Each is
/// remembered once dismissed, so a reader sees a given prompt once — and a
/// config refresh that brings a new one shows it without a restart.
///
/// The soft update waits while Google Play is being asked, and gives way
/// to Play's own update flow when there is one (see
/// [softUpdatePromptProvider]).
class HomePrompts extends ConsumerStatefulWidget {
  const HomePrompts({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<HomePrompts> createState() => _HomePromptsState();
}

class _HomePromptsState extends ConsumerState<HomePrompts> {
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _next());
  }

  Future<void> _next() async {
    if (_showing || !mounted) return;
    final update = ref.read(softUpdatePromptProvider);
    final announcement = ref.read(homeAnnouncementProvider);
    if (update == null && announcement == null) return;

    _showing = true;
    try {
      if (update != null) {
        await _showSoftUpdate(update);
      } else if (announcement != null) {
        await _showAnnouncement(announcement);
      }
    } finally {
      _showing = false;
    }
    // Whatever was queued behind it.
    if (mounted) unawaited(_next());
  }

  Future<void> _showSoftUpdate(AppStatusSoftUpdate update) async {
    final l10n = AppLocalizations.of(context);
    final store = storeUri(
      update.policy,
      packageName: ref.read(packageInfoProvider).packageName,
    );
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.softUpdateTitle),
        content: Text(l10n.softUpdateMessage(update.latest.toString())),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.later),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.updateNow),
          ),
        ],
      ),
    );
    // Declining, or dismissing by tapping outside, both count: the prompt
    // returns only for an even newer version.
    await ref.read(softUpdateDismissedProvider.notifier).dismiss(update.latest);
    if (accepted ?? false) await openStore(store);
  }

  Future<void> _showAnnouncement(Announcement announcement) async {
    final l10n = AppLocalizations.of(context);
    final link = announcement.deepLink;
    final followed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(announcement.title),
        content: SingleChildScrollView(child: Text(announcement.message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.close),
          ),
          if (link != null)
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(announcement.ctaLabel ?? l10n.openInBrowser),
            ),
        ],
      ),
    );
    if (announcement.once) {
      await ref
          .read(dismissedAnnouncementsProvider.notifier)
          .dismiss(announcement.id);
    } else {
      // Shown on every launch, but only once per launch.
      ref.read(_seenThisLaunchProvider.notifier).add(announcement.id);
    }
    if ((followed ?? false) && mounted) {
      await DeepLinkHandler.open(context, link);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(softUpdatePromptProvider, (_, next) {
        if (next != null) unawaited(_next());
      })
      ..listen(homeAnnouncementProvider, (_, next) {
        if (next != null) unawaited(_next());
      });
    return widget.child;
  }
}

/// Repeating announcements already shown in this process.
final _seenThisLaunchProvider = NotifierProvider<_SeenThisLaunch, Set<String>>(
  _SeenThisLaunch.new,
);

final class _SeenThisLaunch extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void add(String id) => state = {...state, id};
}

/// The announcement to show, minus repeating ones already shown this launch.
final homeAnnouncementProvider = Provider<Announcement?>((ref) {
  final announcement = ref.watch(activeAnnouncementProvider);
  if (announcement == null) return null;
  if (!announcement.once &&
      ref.watch(_seenThisLaunchProvider).contains(announcement.id)) {
    return null;
  }
  return announcement;
});
