import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result/result.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/arrow_scroller.dart';
import '../../../../core/widgets/failure_text.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../ads/ad_rules.dart';
import '../../../ads/ad_slot.dart';
import '../../../ipo/presentation/widgets/ipo_card.dart';
import '../providers/news_providers.dart';
import '../widgets/news_tile.dart';

/// IPO headlines, with a way to narrow them to one live issue.
class NewsPage extends ConsumerWidget {
  const NewsPage({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final result = await ref.read(newsProvider.notifier).refresh();
    if (result case Err(:final failure)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final news = ref.watch(newsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.newsTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: switch (news) {
        AsyncValue(:final value?) => SkeletonRefresh(
          onRefresh: () => _refresh(context, ref),
          skeleton: SkeletonList(
            itemBuilder: (_, _) =>
                const ContentWidth(child: NewsTileSkeleton()),
          ),
          child: _NewsList(
            fromCache: value.fromCache,
            savedAt: value.fetchedAt,
          ),
        ),
        AsyncError(:final error) => MessageView(
          icon: Icons.newspaper_rounded,
          title: l10n.newsUnavailable,
          message: failureText(l10n, error),
          actionLabel: l10n.retry,
          onAction: () => unawaited(_refresh(context, ref)),
        ),
        _ => SkeletonList(
          itemBuilder: (_, _) => const ContentWidth(child: NewsTileSkeleton()),
        ),
      },
    );
  }
}

class _NewsList extends ConsumerWidget {
  const _NewsList({required this.fromCache, required this.savedAt});

  final bool fromCache;
  final DateTime savedAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final articles = ref.watch(visibleNewsProvider);
    final companies = ref.watch(companiesInNewsProvider);
    final selected = ref.watch(newsCompanyFilterProvider);
    final filter = ref.read(newsCompanyFilterProvider.notifier);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        // Only the offline notice heads the list now; the tagline and
        // lede were removed at the owner's request.
        if (fromCache)
          ContentWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.newsOffline(Fmt.stamp(savedAt)),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),
        if (companies.isNotEmpty)
          Semantics(
            label: l10n.newsCompanies,
            container: true,
            // Arrows at the ends say the companies scroll, and move them.
            child: Container(
              height: 48,
              // Arrows line up with the cards below.
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ArrowScroller(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    RevealWhenSelected(
                      selected: selected == null,
                      child: _CompanyPill(
                        label: l10n.newsAll,
                        selected: selected == null,
                        onTap: () => filter.select(null),
                      ),
                    ),
                    for (final company in companies) ...[
                      const SizedBox(width: 8),
                      RevealWhenSelected(
                        selected: selected == company.ipo.slug,
                        child: _CompanyPill(
                          label: company.ipo.displayName,
                          count: company.articles.length,
                          monogram: true,
                          selected: selected == company.ipo.slug,
                          onTap: () => filter.select(company.ipo.slug),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        if (articles.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.newsUnavailable, textAlign: TextAlign.center),
          ),
        for (final (index, article) in articles.indexed) ...[
          ContentWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: EntranceFade(
                key: ValueKey(article.link),
                index: index,
                child: NewsTile(article: article, lead: index == 0),
              ),
            ),
          ),
          if (adFollowsCard(index, articles.length))
            ContentWidth(
              child: AdSlot(
                key: ValueKey('news-ad-$index'),
                placement: AdPlacement.newsList,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              ),
            ),
        ],
      ],
    );
  }
}

/// One way to narrow the news: a company's letter, its name and how many
/// stories it has, or "All". The chosen one fills with the brand gradient
/// and lifts; the rest sit quietly on the page.
class _CompanyPill extends StatelessWidget {
  const _CompanyPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.monogram = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  /// Lead with the company's letter; otherwise a grid icon, for "All".
  final bool monogram;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = Motion.reduced(context) ? Duration.zero : Motion.medium;
    final fg = selected ? Colors.white : scheme.onSurface;
    final accent = Color.lerp(scheme.primary, const Color(0xFF52B2D5), 0.55)!;

    return Center(
      child: Semantics(
        button: true,
        selected: selected,
        child: Pressable(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: onTap,
              child: AnimatedContainer(
                duration: duration,
                curve: Motion.enter,
                height: 40,
                padding: EdgeInsets.fromLTRB(5, 5, count == null ? 14 : 6, 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: selected
                      ? LinearGradient(colors: [scheme.primary, accent])
                      : null,
                  color: selected
                      ? null
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  border: Border.all(
                    color: selected
                        ? Colors.transparent
                        : scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (monogram)
                      ClipOval(child: CompanyMonogram(name: label, size: 30))
                    else
                      AnimatedContainer(
                        duration: duration,
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected
                              ? Colors.white.withValues(alpha: 0.22)
                              : scheme.primary.withValues(alpha: 0.12),
                        ),
                        child: Icon(
                          Icons.auto_awesome_mosaic_rounded,
                          size: 16,
                          color: selected ? Colors.white : scheme.primary,
                        ),
                      ),
                    const SizedBox(width: 8),
                    AnimatedDefaultTextStyle(
                      duration: duration,
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: fg,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                      child: Text(label),
                    ),
                    if (count != null) ...[
                      const SizedBox(width: 8),
                      AnimatedContainer(
                        duration: duration,
                        constraints: const BoxConstraints(minWidth: 24),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: selected
                              ? Colors.white.withValues(alpha: 0.24)
                              : scheme.primary.withValues(alpha: 0.12),
                        ),
                        child: Text(
                          '$count',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: selected ? Colors.white : scheme.primary,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
