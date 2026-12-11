import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../ipo/domain/entities/ipo.dart';
import '../../../ipo/presentation/widgets/ipo_ui.dart';
import '../../domain/usecases/news_matching.dart';
import '../providers/news_providers.dart';
import 'news_tile.dart';

/// The newest few headlines on the home screen. Draws nothing until the
/// feed answers, and nothing if it fails: news there is extra, not the page.
class HomeNewsSection extends ConsumerWidget {
  const HomeNewsSection({super.key, this.limit = 3});

  final int limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final articles = ref.watch(newsProvider).value?.articles;
    if (articles == null || articles.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.homeNewsTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  ref.read(newsCompanyFilterProvider.notifier).select(null);
                  context.go(RoutePaths.news);
                },
                child: Text(l10n.seeAll),
              ),
            ],
          ),
          for (final (index, article) in articles.take(limit).indexed) ...[
            // One picture leads the section; the rest stay headlines so
            // the home screen does not turn into the news tab.
            NewsTile(article: article, showImage: index == 0),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// Stories about one IPO, on its detail screen. Absent when there are none.
class IpoNewsSection extends ConsumerWidget {
  const IpoNewsSection({required this.ipo, super.key, this.limit = 5});

  final Ipo ipo;
  final int limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(newsProvider).value?.articles;
    if (articles == null) return const SizedBox.shrink();
    final matched = matchNews(articles, ipo);
    if (matched.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SectionCard(
        title: l10n.newsInTheNews,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final article in matched.take(limit)) ...[
              NewsTile(article: article, showImage: false),
              const SizedBox(height: 8),
            ],
            const NewsCredit(),
          ],
        ),
      ),
    );
  }
}
