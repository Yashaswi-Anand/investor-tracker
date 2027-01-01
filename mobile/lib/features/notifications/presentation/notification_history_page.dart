import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/utils/calendar_date.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/message_view.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../ads/ad_rules.dart';
import '../../ads/ad_slot.dart';
import '../../news/presentation/widgets/news_tile.dart' show newsAge;
import '../domain/notification_settings.dart';
import '../domain/sent_alert.dart';
import 'notification_providers.dart';
import 'push_messages.dart' show openPushLink;

/// The bell on Home: the last [SentAlert.historySize] alerts, grouped by
/// day. Tapping one opens what it linked to, exactly as tapping the
/// notification would.
class NotificationHistoryPage extends ConsumerWidget {
  const NotificationHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(alertHistoryProvider);
    final now = ref.watch(clockProvider)();

    final Widget content = switch (history) {
      AsyncValue(:final value?) when value.isEmpty => _Scrollable(
        child: MessageView(
          icon: Icons.notifications_none,
          title: l10n.notifHistoryEmpty,
          message: l10n.notifHistoryHint,
        ),
      ),
      AsyncValue(:final value?) => _AlertList(alerts: value, now: now),
      AsyncValue(:final error?) => _Scrollable(
        child: MessageView(
          icon: Icons.cloud_off_outlined,
          title: l10n.notifHistoryError,
          message: failureText(l10n, error),
          actionLabel: l10n.notifHistoryRetry,
          onAction: () => ref.invalidate(alertHistoryProvider),
        ),
      ),
      _ => const _HistorySkeleton(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.notifHistoryPageTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SkeletonRefresh(
        onRefresh: () => ref.refresh(alertHistoryProvider.future),
        skeleton: const _HistorySkeleton(),
        child: content,
      ),
    );
  }
}

class _AlertList extends ConsumerWidget {
  const _AlertList({required this.alerts, required this.now});

  final List<SentAlert> alerts;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = CalendarDate.istOf(now);
    final yesterday = CalendarDate.istOf(now.subtract(const Duration(days: 1)));

    String dayLabel(DateTime? sentAt) {
      if (sentAt == null) return '';
      final day = CalendarDate.istOf(sentAt);
      if (day == today) return l10n.notifToday;
      if (day == yesterday) return l10n.notifYesterday;
      return Fmt.date(day, locale: locale, year: day.year != today.year);
    }

    // Day headings between the cards, in the order the alerts came.
    final rows = <Widget>[
      EntranceFade(child: _SummaryCard(count: alerts.length)),
      const AdSlot(
        key: ValueKey('alerts-top-ad'),
        placement: AdPlacement.alertsTop,
      ),
    ];
    String? lastDay;
    for (final (index, alert) in alerts.indexed) {
      final day = dayLabel(alert.sentAt);
      if (day != lastDay) {
        rows.add(_DayHeading(day));
        lastDay = day;
      }
      rows.add(
        EntranceFade(
          key: ValueKey(alert.key),
          index: index + 1,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _AlertCard(alert: alert, now: now),
          ),
        ),
      );
      if (adFollowsCard(index, alerts.length)) {
        rows.add(
          AdSlot(
            key: ValueKey('alerts-ad-$index'),
            placement: AdPlacement.alertsList,
            margin: const EdgeInsets.only(bottom: 10),
          ),
        );
      }
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [for (final row in rows) ContentWidth(child: row)],
    );
  }
}

/// The brand-coloured card on top: what this list is, and how long.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = scheme.onPrimary;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      // Glass over the brand colour: light across the top edge, a bright rim.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0),
          ],
        ),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: BrandColors.gradient(scheme),
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: ink.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.notifications_active_rounded, color: ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.notifHistoryTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.notifHistoryHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ink.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CountUpText(
            value: count,
            format: Fmt.number,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayHeading extends StatelessWidget {
  const _DayHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Row(
        children: [
          Text(
            text.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

/// How each kind of alert looks: icon, colour, and its name.
({IconData icon, Color color, String? label}) _look(
  BuildContext context,
  NotificationType? type,
) {
  final l10n = AppLocalizations.of(context);
  final scheme = Theme.of(context).colorScheme;
  final market = MarketColors.of(context);
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final violet = isDark ? const Color(0xFFB9A4FF) : const Color(0xFF6A4FD8);
  return switch (type) {
    NotificationType.newIpo => (
      icon: Icons.auto_awesome_rounded,
      color: scheme.primary,
      label: l10n.notifNewIpo,
    ),
    NotificationType.ipoOpen => (
      icon: Icons.play_arrow_rounded,
      color: market.up,
      label: l10n.notifOpen,
    ),
    NotificationType.ipoClosing => (
      icon: Icons.timer_rounded,
      color: market.down,
      label: l10n.notifClosing,
    ),
    NotificationType.allotment => (
      icon: Icons.fact_check_rounded,
      color: market.warn,
      label: l10n.notifAllotment,
    ),
    NotificationType.listing => (
      icon: Icons.storefront_rounded,
      color: violet,
      label: l10n.notifListing,
    ),
    NotificationType.listingResult => (
      icon: Icons.trending_up_rounded,
      color: market.up,
      label: l10n.notifResult,
    ),
    null => (
      icon: Icons.notifications_rounded,
      color: scheme.primary,
      label: null,
    ),
  };
}

class _AlertCard extends ConsumerWidget {
  const _AlertCard({required this.alert, required this.now});

  final SentAlert alert;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final look = _look(context, alert.type);
    final isDark = theme.brightness == Brightness.dark;

    return Pressable(
      child: GlassCard(
        tint: look.color,
        child: InkWell(
          onTap: () => openPushLink(ref.read(routerProvider), alert.url),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        look.color.withValues(alpha: isDark ? 0.3 : 0.2),
                        look.color.withValues(alpha: isDark ? 0.12 : 0.07),
                      ],
                    ),
                  ),
                  child: Icon(look.icon, size: 22, color: look.color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alert.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      if (alert.body.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          alert.body,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: muted,
                            height: 1.35,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (look.label case final label?)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: look.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                child: Text(
                                  label,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: look.color,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          if (alert.sentAt != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: muted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  newsAge(
                                    l10n,
                                    alert.sentAt,
                                    now,
                                    locale: locale,
                                  ),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: muted),
              ],
            ),
          ),
        ),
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

/// The summary card and alert cards, while loading.
class _HistorySkeleton extends StatelessWidget {
  const _HistorySkeleton();

  @override
  Widget build(BuildContext context) => SkeletonList(
    header: const ContentWidth(
      child: Padding(
        padding: EdgeInsets.only(bottom: 20),
        child: Skeleton(child: Bone(widthFactor: 1, height: 96, radius: 24)),
      ),
    ),
    itemBuilder: (_, _) => const ContentWidth(child: AlertTileSkeleton()),
  );
}
