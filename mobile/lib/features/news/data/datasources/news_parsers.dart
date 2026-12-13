import '../../domain/entities/news_article.dart';

/// Reader for the website's `/api/news` JSON — IPO Investor's own articles.
/// The same shape is what the app saves on the device for offline reading.

/// Articles from the `/api/news` JSON body, newest first.
List<NewsArticle> parseNewsJson(Object? body) {
  if (body is! Map<String, dynamic>) return const [];
  final raw = body['articles'];
  if (raw is! List<Object?>) return const [];
  return _ordered([
    for (final item in raw)
      if (item is Map<String, dynamic>) ?_fromJson(item),
  ]);
}

NewsArticle? _fromJson(Map<String, dynamic> json) {
  final title = json['title'];
  // `url` is the field the website sends now; `link` is what it sent before,
  // and what copies cached by version 1.0.0 still hold.
  final link = _isWebLink(json['url']) ? json['url'] : json['link'];
  if (title is! String || title.trim().isEmpty || !_isWebLink(link)) {
    return null;
  }
  final published = json['published'];
  final body = json['body'];
  return NewsArticle(
    title: title.trim(),
    link: (link! as String).trim(),
    slug: _text(json['slug']) ?? '',
    summary: _text(json['summary']) ?? '',
    body: body is List<Object?>
        ? [
            for (final paragraph in body)
              if (paragraph is String && paragraph.trim().isNotEmpty)
                paragraph.trim(),
          ]
        : const [],
    image: _isWebLink(json['image']) ? (json['image']! as String).trim() : null,
    card: _isWebLink(json['card']) ? (json['card']! as String).trim() : null,
    aiImage: json['aiImage'] == true && _isWebLink(json['image']),
    company: _text(json['company']),
    ipoSlug: _text(json['ipoSlug']),
    published: published is String
        ? DateTime.tryParse(published)?.toUtc()
        : null,
  );
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

/// Newest first; the first copy of each link wins.
List<NewsArticle> _ordered(List<NewsArticle> articles) {
  final sorted = [...articles]
    ..sort((a, b) {
      final at = a.published;
      final bt = b.published;
      if (at == null && bt == null) return 0;
      if (at == null) return 1;
      if (bt == null) return -1;
      return bt.compareTo(at);
    });
  final seen = <String>{};
  return [
    for (final article in sorted)
      if (seen.add(article.link)) article,
  ];
}

bool _isWebLink(Object? link) =>
    link is String &&
    RegExp(r'^https?://', caseSensitive: false).hasMatch(link.trim());
