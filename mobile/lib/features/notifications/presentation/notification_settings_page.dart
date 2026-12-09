import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/widgets/message_view.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/notification_settings.dart';
import 'notification_providers.dart';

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

    return ListView(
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
                    subtitle: Text(active ? l10n.notifOnHere : l10n.notifPitch),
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
