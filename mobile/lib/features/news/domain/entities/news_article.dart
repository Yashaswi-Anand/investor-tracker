/// One headline from the publisher's feed.
///
/// Headline, link and a trimmed summary only — never the article body. The
/// story stays on the publisher's page, with its byline and advertising.
final class NewsArticle {
  const NewsArticle({
    required this.title,
    required this.link,
    this.summary = '',
    this.published,
  });

  final String title;

  /// Always an http(s) URL; anything else is dropped when the feed is read.
  final String link;
  final String summary;
  final DateTime? published;

  @override
  bool operator ==(Object other) => other is NewsArticle && other.link == link;

  @override
  int get hashCode => link.hashCode;
}

/// The headlines, who published them, and how fresh they are.
final class NewsFeed {
  const NewsFeed({
    required this.articles,
    required this.publisher,
    required this.publisherUrl,
    required this.fetchedAt,
    this.fromCache = false,
  });

  final List<NewsArticle> articles;
  final String publisher;
  final String publisherUrl;
  final DateTime fetchedAt;

  /// True when this is the copy saved on the device, shown offline.
  final bool fromCache;
}
