import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/message_view.dart';
import '../../../core/widgets/motion.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../news/presentation/widgets/news_tile.dart' show newsAge;
import '../domain/notification_settings.dart';
import '../domain/sent_alert.dart';
import 'notification_providers.dart';
import 'push_messages.dart' show openPushLink;

/// The bell on Home: the last [SentAlert.historySize] alerts. Tapping one
/// opens what it linked to, exactly as tapping the notification would.
class NotificationHistoryPage extends ConsumerWidget {
  const NotificationHistoryPage({super.key});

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

    final Widget content = switch (history) {
      AsyncValue(:final value?) when value.isEmpty => _Scrollable(
        child: MessageView(
          icon: Icons.notifications_none,
          title: l10n.notifHistoryEmpty,
          message: l10n.notifHistoryHint,
        ),
      ),
      AsyncValue(:final value?) => ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 32),
        itemCount: value.length + 1,
        separatorBuilder: (context, index) =>
            index == 0 ? const SizedBox.shrink() : const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Text(l10n.notifHistoryHint, style: muted),
            );
          }
          final alert = value[index - 1];
          return ContentWidth(
            child: EntranceFade(
              key: ValueKey(alert.key),
              index: index - 1,
              child: ListTile(
                leading: _TypeIcon(icon: _icon(alert.type)),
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
                onTap: () => openPushLink(ref.read(routerProvider), alert.url),
              ),
            ),
          );
        },
      ),
      AsyncValue(:final error?) => _Scrollable(
        child: MessageView(
          icon: Icons.cloud_off_outlined,
          title: l10n.notifHistoryError,
          message: failureText(l10n, error),
          actionLabel: l10n.notifHistoryRetry,
          onAction: () => ref.invalidate(alertHistoryProvider),
        ),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.notifHistoryPageTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(alertHistoryProvider.future),
        child: content,
      ),
    );
  }
}

/// Lets pull-to-refresh work on the empty and error states too.
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ],
    ),
  );
}

class _TypeIcon extends StatelessWidget {
  const _TypeIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            for (final color in BrandColors.gradient(scheme))
              color.withValues(alpha: 0.18),
          ],
        ),
      ),
      child: Icon(icon, size: 20, color: scheme.primary),
    );
  }
}
