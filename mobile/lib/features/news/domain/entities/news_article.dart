/// One IPO Investor article.
///
/// Written by IPO Investor: the website's writer turns the facts of the
/// day's IPO reporting and our own issue data into original text, so the
/// whole article is ours to show in the app. Nothing here comes from a
/// publisher.
final class NewsArticle {
  const NewsArticle({
    required this.title,
    required this.link,
    this.slug = '',
    this.summary = '',
    this.body = const [],
    this.image,
    this.card,
    this.aiImage = false,
    this.company,
    this.ipoSlug,
    this.published,
  });

  final String title;

  /// The article's page on the website, always an http(s) URL. The
  /// identity of an article, and what Share sends.
  final String link;

  /// The website's slug; the app's own address is `/news/<slug>`.
  final String slug;
  final String summary;

  /// The paragraphs. Empty only for a copy cached by an older version.
  final List<String> body;

  /// The article's picture: its AI photo, or its branded card on the
  /// website.
  final String? image;

  /// The branded card, shown if the AI photo fails to load.
  final String? card;

  /// [image] is an AI-generated photo, labelled as one wherever it shows.
  final bool aiImage;
  final String? company;

  /// The IPO the article was written about, when there is one.
  final String? ipoSlug;
  final DateTime? published;

  @override
  bool operator ==(Object other) => other is NewsArticle && other.link == link;

  @override
  int get hashCode => link.hashCode;
}

/// The articles and how fresh they are.
final class NewsFeed {
  const NewsFeed({
    required this.articles,
    required this.fetchedAt,
    this.fromCache = false,
  });

  final List<NewsArticle> articles;
  final DateTime fetchedAt;

  /// True when this is the copy saved on the device, shown offline.
  final bool fromCache;
}
