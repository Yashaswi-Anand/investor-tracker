import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/message_view.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../news/presentation/widgets/news_tile.dart' show newsAge;
import '../domain/notification_settings.dart';
import '../domain/sent_alert.dart';
import 'notification_providers.dart';
import 'push_messages.dart' show openPushLink;

/// The master switch, one switch per alert type, and the permission state.
///
/// With the master off the six switches grey out but keep their positions,
/// so turning it back on restores exactly what was chosen.
class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage>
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

  // Back from the system settings: the permission may have changed there.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(notificationControllerProvider.notifier).recheck());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(notificationControllerProvider);
    final available = ref.watch(
      notificationRepositoryProvider.select((r) => r.available),
    );

    ref.listen(notificationControllerProvider, (previous, next) {
      final failure = next.value?.lastFailure;
      if (failure != null && failure != previous?.value?.lastFailure) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.notifSaveFailed)));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.notifTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: switch (state) {
        AsyncValue(:final value?) => _Body(state: value, available: available),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state, required this.available});

  final NotificationState state;
  final bool available;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(notificationControllerProvider.notifier);
    final blocked = state.permission == PushPermission.denied;
    final active = state.active;
    final deviceId = ref.read(notificationRepositoryProvider).deviceId;

    final types = [
      (NotificationType.newIpo, l10n.notifNewIpo, l10n.notifNewIpoHint),
      (NotificationType.ipoOpen, l10n.notifOpen, l10n.notifOpenHint),
      (NotificationType.ipoClosing, l10n.notifClosing, l10n.notifClosingHint),
      (
        NotificationType.allotment,
        l10n.notifAllotment,
        l10n.notifAllotmentHint,
      ),
      (NotificationType.listing, l10n.notifListing, l10n.notifListingHint),
      (NotificationType.listingResult, l10n.notifResult, l10n.notifResultHint),
    ];

    return RefreshIndicator(
      onRefresh: () => ref.refresh(alertHistoryProvider.future),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ContentWidth(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      title: Text(
                        l10n.notifAlertsTitle,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        active ? l10n.notifOnHere : l10n.notifPitch,
                      ),
                      value: active,
                      onChanged: !available || state.busy
                          ? null
                          : (on) => unawaited(controller.setEnabled(on)),
                    ),
                    if (!available)
                      _Note(text: l10n.notifUnavailable)
                    else if (blocked)
                      _Note(
                        text: l10n.notifBlocked,
                        warn: true,
                        action: TextButton(
                          onPressed: () => unawaited(_openSystemSettings()),
                          child: Text(l10n.notifOpenSettings),
                        ),
                      )
                    else if (!active &&
                        state.permission == PushPermission.notDetermined)
                      _Note(text: l10n.notifAsks),
                    const Divider(height: 24),
                    for (final (type, label, hint) in types)
                      SwitchListTile(
                        title: Text(
                          label,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(hint),
                        value: state.settings.prefs[type] ?? true,
                        onChanged: !active || state.busy
                            ? null
                            : (on) => unawaited(controller.setType(type, on)),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const ContentWidth(child: _AlertHistory()),
          const SizedBox(height: 12),
          ContentWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.notifSavedHere,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    '${l10n.notifDeviceId}: $deviceId',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// This app's notification page in system settings.
  static Future<void> _openSystemSettings() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await launchUrl(Uri.parse('app-settings:'));
      } else {
        await const MethodChannel(
          'com.socialriser.investor/system',
        ).invokeMethod<void>('openNotificationSettings');
      }
    } on Object catch (error) {
      debugPrint('Could not open notification settings: $error');
    }
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, this.warn = false, this.action});

  final String text;
  final bool warn;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: warn ? scheme.errorContainer : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: warn
                        ? scheme.onErrorContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}

/// The last [SentAlert.historySize] alerts; tapping one opens what it
/// linked to, exactly as tapping the notification would.
class _AlertHistory extends ConsumerWidget {
  const _AlertHistory();

  static IconData _icon(NotificationType? type) => switch (type) {
    NotificationType.newIpo => Icons.fiber_new_outlined,
    NotificationType.ipoOpen => Icons.play_circle_outline,
    NotificationType.ipoClosing => Icons.timer_outlined,
    NotificationType.allotment => Icons.fact_check_outlined,
    NotificationType.listing => Icons.storefront_outlined,
    NotificationType.listingResult => Icons.trending_up,
    null => Icons.notifications_none,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final history = ref.watch(alertHistoryProvider);
    final now = ref.watch(clockProvider)();
    final locale = Localizations.localeOf(context).languageCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(
                l10n.notifHistoryTitle,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(l10n.notifHistoryHint),
            ),
            switch (history) {
              AsyncValue(:final value?) when value.isEmpty => Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Text(l10n.notifHistoryEmpty, style: muted),
              ),
              AsyncValue(:final value?) => Column(
                children: [
                  for (final alert in value)
                    ListTile(
                      key: ValueKey(alert.key),
                      leading: Icon(_icon(alert.type)),
                      title: Text(
                        alert.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (alert.body.isNotEmpty) Text(alert.body),
                          if (alert.sentAt != null)
                            Text(
                              newsAge(l10n, alert.sentAt, now, locale: locale),
                              style: muted,
                            ),
                        ],
                      ),
                      onTap: () =>
                          openPushLink(ref.read(routerProvider), alert.url),
                    ),
                ],
              ),
              AsyncValue(hasError: true) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
                child: Row(
                  children: [
                    Expanded(child: Text(l10n.notifHistoryError, style: muted)),
                    TextButton(
                      onPressed: () => ref.invalidate(alertHistoryProvider),
                      child: Text(l10n.notifHistoryRetry),
                    ),
                  ],
                ),
              ),
              _ => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
            },
          ],
        ),
      ),
    );
  }
}
