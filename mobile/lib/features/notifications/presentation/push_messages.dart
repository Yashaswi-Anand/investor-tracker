import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/deep_link_handler.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'notification_providers.dart';

/// Messenger for app-wide snackbars; given to MaterialApp.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Push messages while the app runs.
///
/// * Tapped while the app was closed or in the background: opens the screen
///   the alert links to (an IPO, or allotment).
/// * Arriving while the app is open: Android shows nothing on its own, so a
///   snackbar carries the alert, with View.
/// * A rotated token: the registration is rewritten.
///
/// Does nothing in a build without Firebase.
class PushMessages extends ConsumerStatefulWidget {
  const PushMessages({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PushMessages> createState() => _PushMessagesState();
}

class _PushMessagesState extends ConsumerState<PushMessages> {
  final List<StreamSubscription<Object?>> _subscriptions = [];

  @override
  void initState() {
    super.initState();
    if (!ref.read(firebaseReadyProvider)) return;
    final messaging = FirebaseMessaging.instance;
    _subscriptions
      ..add(FirebaseMessaging.onMessageOpenedApp.listen(_open))
      ..add(FirebaseMessaging.onMessage.listen(_foreground))
      ..add(
        // ignore: deprecated_member_use — see NotificationRepositoryImpl.
        messaging.onTokenRefresh.listen(
          (_) => unawaited(
            ref.read(notificationRepositoryProvider).refreshRegistration(),
          ),
        ),
      );
    unawaited(
      messaging.getInitialMessage().then((message) {
        if (message != null) _open(message);
      }),
    );
    unawaited(ref.read(notificationRepositoryProvider).refreshRegistration());
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  void _open(RemoteMessage message) =>
      openPushLink(ref.read(routerProvider), message.data['url'] as String?);

  void _foreground(RemoteMessage message) {
    final title =
        message.notification?.title ?? message.data['title'] as String?;
    if (title == null) return;
    final context = rootNavigatorKey.currentContext;
    final l10n = context == null ? null : AppLocalizations.of(context);
    scaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(title),
          duration: const Duration(seconds: 6),
          action: message.data['url'] == null || l10n == null
              ? null
              : SnackBarAction(
                  label: l10n.notifView,
                  onPressed: () => _open(message),
                ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Opens the screen an alert links to.
///
/// `go`, never `push`: alert links point at tab roots ("/ipo") as well as
/// details, and pushing a location that contains the tab shell onto a stack
/// that already has it puts the shell's page in the navigator twice — the
/// "!keyReservation.contains(key)" crash, reproduced by tapping an alert
/// while the settings screen was open. `go` builds the right stack in one
/// step (tabs, then the IPO) and is harmless to repeat, so a message that
/// arrives through both getInitialMessage and onMessageOpenedApp cannot
/// open the same screen twice either.
void openPushLink(GoRouter router, String? url) {
  final target = DeepLinkHandler.resolve(url);
  switch (target) {
    case InAppTarget(:final location):
      router.go(location);
    case WebsiteTarget() || ExternalTarget():
      final context = rootNavigatorKey.currentContext;
      if (context != null) unawaited(DeepLinkHandler.open(context, url));
    case null:
      break;
  }
}
