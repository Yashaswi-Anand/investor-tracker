import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/router/deep_link_handler.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/message_view.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../notifications/presentation/notification_providers.dart';

/// Where a reader removes what we hold about them, as Google Play requires.
///
/// The app itself has no sign-in, so the only thing it keeps on our servers
/// is this phone's push registration — deleted here. Accounts (Google or
/// phone sign-in, saved PANs, allotment history) exist only on the website,
/// so for those this screen sends the reader to its deletion page.
class DeleteDataPage extends ConsumerStatefulWidget {
  const DeleteDataPage({super.key});

  /// The website's public page about deleting an account, also the URL
  /// given to Google Play.
  static const String accountDeletionPath = '/delete-account';

  @override
  ConsumerState<DeleteDataPage> createState() => _DeleteDataPageState();
}

class _DeleteDataPageState extends ConsumerState<DeleteDataPage> {
  bool _busy = false;
  bool _done = false;

  Future<void> _deletePhoneData() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteDeviceConfirmTitle),
        content: Text(l10n.deleteDeviceConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteDeviceConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final result = await ref
        .read(notificationControllerProvider.notifier)
        .deleteDeviceData();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _done = result.isOk;
    });
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.deleteDeviceDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.deleteDataTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.deleteDataIntro,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                _Section(
                  icon: Icons.phone_android_rounded,
                  title: l10n.deleteDeviceTitle,
                  body: l10n.deleteDeviceBody,
                  action: FilledButton.icon(
                    key: const ValueKey('delete-device-data'),
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.error,
                      foregroundColor: scheme.onError,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _busy || _done
                        ? null
                        : () => unawaited(_deletePhoneData()),
                    icon: _busy
                        ? SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: scheme.onError,
                            ),
                          )
                        : Icon(
                            _done
                                ? Icons.check_rounded
                                : Icons.delete_outline_rounded,
                          ),
                    label: Text(
                      _done ? l10n.deleteDeviceDone : l10n.deleteDeviceAction,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _Section(
                  icon: Icons.person_outline_rounded,
                  title: l10n.deleteAccountTitle,
                  body: l10n.deleteAccountBody,
                  action: OutlinedButton.icon(
                    key: const ValueKey('open-account-deletion'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => unawaited(
                      DeepLinkHandler.open(
                        context,
                        DeleteDataPage.accountDeletionPath,
                      ),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(l10n.deleteAccountAction),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            action,
          ],
        ),
      ),
    );
  }
}
