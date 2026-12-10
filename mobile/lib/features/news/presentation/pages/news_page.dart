import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result/result.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/failure_text.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/gen/app_localizations.dart';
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
        ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.newsKicker,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.newsLede(NewsSource.publisher),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (fromCache) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.newsOffline(Fmt.stamp(savedAt)),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (companies.isNotEmpty)
          Semantics(
            label: l10n.newsCompanies,
            container: true,
            child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final (index, chip) in [
                    (null, l10n.newsAll),
                    for (final company in companies)
                      (
                        company.ipo.slug,
                        '${company.ipo.displayName} '
                            '${company.articles.length}',
                      ),
                  ].indexed) ...[
                    if (index > 0) const SizedBox(width: 8),
                    Center(
                      child: ChoiceChip(
                        label: Text(chip.$2),
                        selected: selected == chip.$1,
                        onSelected: (_) => filter.select(chip.$1),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        if (articles.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.newsUnavailable, textAlign: TextAlign.center),
          ),
        for (final (index, article) in articles.indexed)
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
        const ContentWidth(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: NewsCredit(),
          ),
        ),
      ],
    );
  }
}
