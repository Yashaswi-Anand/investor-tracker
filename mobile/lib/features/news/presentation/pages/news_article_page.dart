import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/env.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/news_article.dart';
import '../../domain/highlight.dart';
import '../providers/news_providers.dart';
import '../widgets/news_tile.dart';

/// One IPO Investor article, read in the app.
///
/// The article comes from the loaded news feed — the feed carries every
/// article whole, so this screen works offline from the saved copy too. A
/// link to an article that is not in the feed (an old one, or a link opened
/// before the feed loaded and failed) offers the website instead.
class NewsArticlePage extends ConsumerWidget {
  const NewsArticlePage({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final feed = ref.watch(newsProvider);
    final article = ref.watch(newsArticleProvider(slug));

    if (article == null) {
      return Scaffold(
        appBar: AppBar(),
        body: feed.isLoading && !feed.hasValue
            ? const Center(child: CircularProgressIndicator())
            : MessageView(
                icon: Icons.article_outlined,
                title: l10n.newsArticleMissing,
                message: '',
                actionLabel: l10n.openInBrowser,
                onAction: () => unawaited(
                  openOnWebsite(
                    '${Env.websiteUrl}${RoutePaths.newsArticle(slug)}',
                  ),
                ),
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l10n.actionShare,
            icon: const Icon(Icons.share_outlined),
            onPressed: () => unawaited(_share(article)),
          ),
        ],
      ),
      body: _ArticleBody(article: article),
    );
  }

  Future<void> _share(NewsArticle article) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: '${article.title}\n${article.link}',
          subject: article.title,
        ),
      );
    } on Object catch (error) {
      debugPrint('Could not share ${article.link}: $error');
    }
  }
}

/// Opens the article's page on the website in a browser tab.
///
/// Straight to the browser, not through DeepLinkHandler: that sends our own
/// `/news/<slug>` links back to this screen, which is exactly what this is
/// the way out of.
Future<void> openOnWebsite(String link) async {
  final uri = Uri.tryParse(link);
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  } on Object catch (error) {
    debugPrint('Could not open $link: $error');
  }
}

class _ArticleBody extends StatelessWidget {
  const _ArticleBody({required this.article});

  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final muted = theme.colorScheme.onSurfaceVariant;
    // An article cached by version 1.0.0 has no body: its summary is all
    // there is, and the website has the rest.
    final paragraphs = article.body.isNotEmpty
        ? article.body
        : [if (article.summary.isNotEmpty) article.summary];
    final ipoSlug = article.ipoSlug;

    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (article.company != null) ...[
                  Text(
                    article.company!.toUpperCase(),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    article.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                ),
                if (article.body.isNotEmpty && article.summary.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    article.summary,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: muted,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  [
                    NewsSource.author,
                    if (article.published != null)
                      Fmt.stamp(article.published, locale: locale),
                  ].join(' · '),
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        if (article.image != null)
          ContentWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 1200 / 630,
                  child: NewsPicture(article: article),
                ),
              ),
            ),
          ),
        ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final paragraph in paragraphs) ...[
                  // Its key figures and dates stand out (domain/highlight).
                  Text.rich(
                    TextSpan(
                      children: [
                        for (final part in splitHighlights(paragraph))
                          TextSpan(
                            text: part.text,
                            style: part.key
                                ? TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
                                    backgroundColor: theme.colorScheme.primary
                                        .withValues(alpha: 0.16),
                                  )
                                : null,
                          ),
                      ],
                    ),
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                  ),
                  const SizedBox(height: 14),
                ],
                if (article.body.isEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: Text(l10n.openInBrowser),
                      onPressed: () => unawaited(openOnWebsite(article.link)),
                    ),
                  ),
                if (ipoSlug != null) ...[
                  const SizedBox(height: 6),
                  FilledButton.tonalIcon(
                    icon: const Icon(Icons.insights_rounded),
                    label: Text(l10n.newsViewIpo),
                    onPressed: () =>
                        unawaited(context.push(RoutePaths.ipoDetail(ipoSlug))),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  l10n.newsArticleDisclaimer,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
