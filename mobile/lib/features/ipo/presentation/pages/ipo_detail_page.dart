import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/env.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/router/deep_link_handler.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/failure_text.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../news/presentation/widgets/news_sections.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/gmp_series.dart';
import '../providers/ipo_providers.dart';
import '../widgets/ipo_charts.dart';
import '../widgets/ipo_ui.dart';

/// Everything about one IPO.
///
/// Draws at once from the list row when there is one, then fills in the
/// detail (about, financials, history) as it arrives.
class IpoDetailPage extends ConsumerWidget {
  const IpoDetailPage({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(ipoDetailProvider(slug));
    final ipo = detail.value ?? ref.watch(ipoPreviewProvider(slug));

    Future<void> reload() async {
      ref
        ..invalidate(ipoDetailProvider(slug))
        ..invalidate(gmpHistoryProvider(slug))
        ..invalidate(subscriptionHistoryProvider(slug));
      try {
        await ref.read(ipoDetailProvider(slug).future);
      } on Object {
        // The screen shows what it has; the error is on the provider.
      }
    }

    if (ipo == null) {
      return Scaffold(
        appBar: AppBar(),
        body: switch (detail) {
          AsyncError(error: ServerFailure(statusCode: 404)) => MessageView(
            icon: Icons.search_off_rounded,
            title: l10n.ipoNotFound,
            message: '',
            actionLabel: l10n.openInBrowser,
            onAction: () => unawaited(
              DeepLinkHandler.open(context, '${Env.websiteUrl}/ipo/$slug'),
            ),
          ),
          AsyncError(:final error) => MessageView(
            icon: Icons.cloud_off_rounded,
            title: l10n.errorGeneric,
            message: failureText(l10n, error),
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(ipoDetailProvider(slug)),
          ),
          _ => SkeletonList(
            count: 4,
            itemBuilder: (_, index) =>
                ContentWidth(child: _DetailSkeleton(index: index)),
          ),
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          ipo.displayName,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: l10n.actionShare,
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: () => unawaited(_share(context, ipo)),
          ),
        ],
      ),
      body: SkeletonRefresh(
        onRefresh: reload,
        skeleton: SkeletonList(
          count: 4,
          itemBuilder: (_, index) =>
              ContentWidth(child: _DetailSkeleton(index: index)),
        ),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
          children: [
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(ipo: ipo),
                  const SizedBox(height: 16),
                  _IssueDetails(ipo: ipo),
                  const SizedBox(height: 12),
                  _Timetable(ipo: ipo),
                  const SizedBox(height: 12),
                  _GmpHistory(ipo: ipo),
                  const SizedBox(height: 12),
                  _Subscription(ipo: ipo),
                  if (ipo.details.financials case final financials?) ...[
                    const SizedBox(height: 12),
                    SectionCard(
                      title: l10n.sectionFinancials,
                      child: FinancialsView(financials: financials),
                    ),
                  ],
                  if (ipo.details.about != null) ...[
                    const SizedBox(height: 12),
                    _About(ipo: ipo),
                  ],
                  if (ipo.details.strengths.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SectionCard(
                      title: l10n.sectionStrengths,
                      child: _Bullets(items: ipo.details.strengths),
                    ),
                  ],
                  if (ipo.details.risks.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SectionCard(
                      title: l10n.sectionRisks,
                      child: _Bullets(items: ipo.details.risks),
                    ),
                  ],
                  if (ipo.leadManagers.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SectionCard(
                      title: l10n.sectionLeadManagers,
                      child: _Bullets(items: ipo.leadManagers),
                    ),
                  ],
                  IpoNewsSection(ipo: ipo),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A summary, not a bare link: a URL alone in a group chat tells nobody
  /// whether it is worth opening. Lines with no figure are left out.
  static Future<void> _share(BuildContext context, Ipo ipo) async {
    final l10n = AppLocalizations.of(context);
    final lines = <String>['${ipo.name} IPO'];
    if (ipo.gmp != null) {
      final est = ipo.estimatedListing == null
          ? ''
          : ' → ${Fmt.inr(ipo.estimatedListing)}';
      final pct = ipo.gmpPercent == null
          ? ''
          : ' (${Fmt.percent(ipo.gmpPercent)})';
      lines.add('${l10n.labelGmp} ${Fmt.inr(ipo.gmp)}$est$pct');
    }
    final band = priceBand(ipo);
    if (band != Fmt.dash) lines.add('${l10n.labelPriceBand} $band');
    if (ipo.minInvestment != null) {
      lines.add('${l10n.labelMinInvestment} ${Fmt.inr(ipo.minInvestment)}');
    }
    if (ipo.openDate != null || ipo.closeDate != null) {
      lines.add('${Fmt.date(ipo.openDate)} – ${Fmt.date(ipo.closeDate)}');
    }
    lines
      ..add('${boardLabel(l10n, ipo.board)} · ${statusLabel(l10n, ipo.status)}')
      ..add('${Env.websiteUrl}${RoutePaths.ipoDetail(ipo.slug)}');
    await SharePlus.instance.share(
      ShareParams(text: lines.join('\n'), subject: '${ipo.name} IPO'),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.ipo});

  final Ipo ipo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = ref.watch(istTodayProvider);
    final countdown = timelineLabel(l10n, ipo, today);
    final allotmentOut =
        ipo.status == IpoStatus.allotment ||
        ipo.status == IpoStatus.listed ||
        ipo.status == IpoStatus.closed;

    final stats = <Widget>[
      StatTile(
        label: l10n.labelGmp,
        note: ipo.gmpUpdatedAt == null
            ? null
            : l10n.gmpUpdated(Fmt.stamp(ipo.gmpUpdatedAt, locale: locale)),
        child: GmpValue(ipo: ipo),
      ),
      StatTile(label: l10n.labelPriceBand, child: Text(priceBand(ipo))),
      StatTile(label: l10n.labelIssueSize, child: Text(issueSize(ipo))),
      StatTile(label: l10n.labelLotSize, child: Text(Fmt.number(ipo.lotSize))),
      StatTile(
        label: l10n.labelMinInvestment,
        note: minLotsNote(l10n, ipo),
        child: Text(Fmt.inr(ipo.minInvestment)),
      ),
      if (ipo.listingPrice != null)
        StatTile(
          label: l10n.labelListedAt,
          note: ipo.listingGainPct == null
              ? null
              : Fmt.percent(ipo.listingGainPct),
          child: Text(Fmt.inr(ipo.listingPrice)),
        )
      else
        StatTile(
          label: l10n.labelEstListing,
          child: Text(Fmt.inr(ipo.estimatedListing)),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusPill(status: ipo.status),
            BoardPill(board: ipo.board),
            if (ipo.symbol != null) Pill(label: ipo.symbol!),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          header: true,
          child: Text(
            '${ipo.name} IPO',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          [
            '${Fmt.date(ipo.openDate, locale: locale, year: true)} – '
                '${Fmt.date(ipo.closeDate, locale: locale, year: true)}',
            ?countdown?.text,
          ].join(' · '),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 520 ? 3 : 2;
                final width =
                    (constraints.maxWidth - 16 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 16,
                  runSpacing: 18,
                  children: [
                    for (final stat in stats)
                      SizedBox(width: width, child: stat),
                  ],
                );
              },
            ),
          ),
        ),
        if (allotmentOut || ipo.registrarUrl != null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (allotmentOut)
                FilledButton.icon(
                  icon: const Icon(Icons.verified_rounded),
                  label: Text(l10n.actionCheckAllotment),
                  onPressed: () =>
                      unawaited(DeepLinkHandler.open(context, '/allotment')),
                ),
              if (ipo.registrarUrl != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(l10n.actionRegistrar),
                  onPressed: () => unawaited(
                    DeepLinkHandler.open(context, ipo.registrarUrl),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _IssueDetails extends StatelessWidget {
  const _IssueDetails({required this.ipo});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final split = ipo.details.issueSplit;

    String? half(double? crore, double? shares) {
      if (crore != null) return Fmt.crore(crore, exact: true);
      if (shares != null) return l10n.shareCount(Fmt.number(shares));
      return null;
    }

    final fresh = split == null
        ? null
        : half(split.freshCrore, split.freshShares);
    final ofs = split == null ? null : half(split.ofsCrore, split.ofsShares);

    return SectionCard(
      title: l10n.sectionIssueDetails,
      child: Column(
        children: [
          KeyValueRow(label: l10n.labelPriceBand, value: Text(priceBand(ipo))),
          KeyValueRow(
            label: l10n.labelLotSize,
            value: Text(
              ipo.lotSize == null
                  ? Fmt.dash
                  : l10n.shareCount(Fmt.number(ipo.lotSize)),
            ),
          ),
          KeyValueRow(
            label: l10n.labelMinInvestment,
            value: Text(
              [Fmt.inr(ipo.minInvestment), ?minLotsNote(l10n, ipo)].join('\n'),
            ),
          ),
          KeyValueRow(
            label: l10n.labelFaceValue,
            value: Text(Fmt.inr(ipo.faceValue)),
          ),
          KeyValueRow(label: l10n.labelIssueSize, value: Text(issueSize(ipo))),
          if (fresh != null)
            KeyValueRow(label: l10n.labelFreshIssue, value: Text(fresh)),
          if (ofs != null)
            KeyValueRow(label: l10n.labelOfferForSale, value: Text(ofs)),
          if (ipo.details.issueType != null)
            KeyValueRow(
              label: l10n.labelIssueType,
              value: Text(ipo.details.issueType!),
            ),
          if (ipo.details.exchanges.isNotEmpty)
            KeyValueRow(
              label: l10n.labelListingAt,
              value: Text(ipo.details.exchanges.join(' · ')),
            ),
          KeyValueRow(
            label: l10n.labelRegistrar,
            value: Text(ipo.registrar ?? Fmt.dash),
          ),
        ],
      ),
    );
  }
}

class _Timetable extends ConsumerWidget {
  const _Timetable({required this.ipo});

  final Ipo ipo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = ref.watch(istTodayProvider);
    final steps = [
      (l10n.stepOpen, ipo.openDate),
      (l10n.stepClose, ipo.closeDate),
      (l10n.stepAllotment, ipo.allotmentDate),
      (l10n.stepRefunds, ipo.refundDate),
      (l10n.stepDemat, ipo.dematDate),
      (l10n.stepListing, ipo.listingDate),
    ].where((step) => step.$2 != null).toList();

    return SectionCard(
      title: l10n.sectionTimetable,
      child: steps.isEmpty
          ? Text(l10n.datesTba)
          : Column(
              children: [
                for (final (index, (label, date)) in steps.indexed)
                  _Step(
                    label: label,
                    date: Fmt.date(date, locale: locale, year: true),
                    done: !date!.isAfter(today),
                    isToday: date == today,
                    last: index == steps.length - 1,
                    theme: theme,
                  ),
              ],
            ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    required this.date,
    required this.done,
    required this.isToday,
    required this.last,
    required this.theme,
  });

  final String label;
  final String date;
  final bool done;
  final bool isToday;
  final bool last;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final scheme = theme.colorScheme;
    final dot = done ? scheme.primary : scheme.outlineVariant;
    return MergeSemantics(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 24,
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  Icon(
                    done ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: 16,
                    color: dot,
                  ),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        color: dot,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: isToday
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      date,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: done ? null : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GmpHistory extends ConsumerWidget {
  const _GmpHistory({required this.ipo});

  final Ipo ipo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final history = ref.watch(gmpHistoryProvider(ipo.slug));
    final market = MarketColors.of(context);

    final Widget body = switch (history) {
      AsyncData(:final value) when value.isEmpty => Text(l10n.gmpEmpty),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (value.length > 1) ...[
            GmpLineChart(days: value),
            const SizedBox(height: 12),
          ],
          for (final (day, previous) in _lastDays(value, 7))
            KeyValueRow(
              label: Fmt.date(day.date, locale: locale),
              value: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: Fmt.inr(day.gmp)),
                    if (previous != null &&
                        Fmt.delta(day.gmp - previous.gmp) != null)
                      TextSpan(
                        text: '  ${Fmt.delta(day.gmp - previous.gmp)}',
                        style: TextStyle(
                          color: market.forSign(day.gmp - previous.gmp),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
      AsyncError() => Text(l10n.errorNetwork),
      _ => LoadingSemantics(
        child: Skeleton(
          child: Column(
            children: [
              for (var i = 0; i < 4; i++)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [Bone(width: 64), Spacer(), Bone(width: 56)],
                  ),
                ),
            ],
          ),
        ),
      ),
    };

    return SectionCard(
      title: l10n.sectionGmpHistory,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          body,
          const SizedBox(height: 10),
          Text(
            l10n.gmpDisclaimer,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// The newest [count] days, newest first, each with the day before it.
  static List<(DailyGmp, DailyGmp?)> _lastDays(List<DailyGmp> days, int count) {
    final out = <(DailyGmp, DailyGmp?)>[];
    for (var i = days.length - 1; i >= 0 && out.length < count; i--) {
      out.add((days[i], i > 0 ? days[i - 1] : null));
    }
    return out;
  }
}

class _Subscription extends StatelessWidget {
  const _Subscription({required this.ipo});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SectionCard(
      title: l10n.sectionSubscription,
      child: ipo.hasSubscription
          ? SubscriptionBars(ipo: ipo)
          : Text(l10n.subscriptionEmpty),
    );
  }
}

class _About extends StatelessWidget {
  const _About({required this.ipo});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = ipo.details;
    return SectionCard(
      title: l10n.sectionAbout(ipo.displayName),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (details.sector != null) ...[
            Pill(label: details.sector!),
            const SizedBox(height: 10),
          ],
          Text(
            details.about!,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          if (details.promoters != null) ...[
            const SizedBox(height: 8),
            KeyValueRow(
              label: l10n.labelPromoters,
              value: Text(details.promoters!),
            ),
          ],
        ],
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 10),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The detail page's shape while it loads: the headline figures, the
/// GMP chart, then the facts.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) => switch (index) {
    0 => const BoneCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Bone(width: 54, height: 22, radius: 11),
              SizedBox(width: 6),
              Bone(width: 76, height: 22, radius: 11),
            ],
          ),
          SizedBox(height: 18),
          Bone(width: 60, height: 10),
          SizedBox(height: 8),
          Bone(width: 130, height: 26),
          SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: Bone(widthFactor: 0.8, height: 14)),
              Expanded(child: Bone(widthFactor: 0.8, height: 14)),
            ],
          ),
        ],
      ),
    ),
    1 => const BoneCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Bone(width: 110, height: 14),
          SizedBox(height: 16),
          Bone(widthFactor: 1, height: 150, radius: 12),
        ],
      ),
    ),
    _ => const BoneCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Bone(width: 120, height: 14),
          SizedBox(height: 16),
          Bone(widthFactor: 1, height: 11),
          SizedBox(height: 10),
          Bone(widthFactor: 0.9, height: 11),
          SizedBox(height: 10),
          Bone(widthFactor: 0.7, height: 11),
        ],
      ),
    ),
  };
}
