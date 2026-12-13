import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/remote_image.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/news_article.dart';
import '../providers/news_providers.dart';

/// "12 min ago", "3 hours ago", "1 day ago" — then the date, because past a
/// couple of days "5 days ago" stops meaning anything. As on the website.
String newsAge(
  AppLocalizations l10n,
  DateTime? published,
  DateTime now, {
  String? locale,
}) {
  if (published == null) return '';
  final minutes = now.difference(published).inMinutes;
  if (minutes < 1) return l10n.newsJustNow;
  if (minutes < 60) return l10n.newsMinutesAgo(minutes);
  final hours = (minutes / 60).round();
  if (hours < 24) return l10n.newsHoursAgo(hours);
  final days = (hours / 24).round();
  if (days <= 2) return l10n.newsDaysAgo(days);
  return Fmt.date(CalendarDate.istOf(published), locale: locale, year: true);
}

/// Opens an article on its own screen in the app.
void openArticle(BuildContext context, NewsArticle article) {
  if (article.slug.isEmpty) return;
  unawaited(GoRouter.of(context).push(RoutePaths.newsArticle(article.slug)));
}

/// One article in a list: its card image, headline and summary.
class NewsTile extends ConsumerWidget {
  const NewsTile({
    required this.article,
    super.key,
    this.lead = false,
    this.showImage = true,
  });

  final NewsArticle article;

  /// The first story on the page, set a little larger.
  final bool lead;

  /// False in compact lists, such as the one on an IPO's screen.
  final bool showImage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final age = newsAge(
      l10n,
      article.published,
      ref.watch(nowProvider),
      locale: locale,
    );
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openArticle(context, article),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showImage && article.image != null)
              AspectRatio(
                aspectRatio: 1200 / 630,
                child: NewsPicture(article: article),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      article.company ?? NewsSource.author,
                      if (age.isNotEmpty) age,
                    ].join(' · '),
                    style: theme.textTheme.labelMedium?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    article.title,
                    style:
                        (lead
                                ? theme.textTheme.titleLarge
                                : theme.textTheme.titleMedium)
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                  ),
                  if (article.summary.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      article.summary,
                      maxLines: lead ? 4 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        Text(
                          l10n.newsReadStory,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An article's picture: its AI photo with an "AI image" label, or its
/// branded card. If the photo fails to load, the card takes its place,
/// without the label.
class NewsPicture extends StatelessWidget {
  const NewsPicture({required this.article, super.key});

  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    if (!article.aiImage) return RemoteImage(url: article.image);
    final card = article.card;
    return RemoteImage(
      url: article.image,
      errorFallback: card == null ? null : RemoteImage(url: card),
      overlay: Align(
        alignment: AlignmentDirectional.topStart,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xB808141A),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              child: Text(
                AppLocalizations.of(context).newsAiImage,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
