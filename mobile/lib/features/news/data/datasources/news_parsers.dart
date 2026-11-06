import '../../domain/entities/news_article.dart';

/// Readers for the two shapes news arrives in: the website's JSON
/// (`/api/news`) and the publisher's RSS, used only when the website is
/// unreachable. The RSS reader is a port of `parseFeed` in web/lib/news.js —
/// a small regex reader rather than an XML package, for five fields of one
/// feed.

/// Summaries are trimmed to this many characters, as on the website.
const int summaryLimit = 180;

/// Articles from the `/api/news` JSON body.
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
  final link = json['link'];
  if (title is! String || title.trim().isEmpty || !_isWebLink(link)) {
    return null;
  }
  final summary = json['summary'];
  final published = json['published'];
  return NewsArticle(
    title: title.trim(),
    link: (link! as String).trim(),
    summary: summary is String ? summary.trim() : '',
    published: published is String
        ? DateTime.tryParse(published)?.toUtc()
        : null,
  );
}

/// Articles from an RSS document, newest first, de-duplicated by link.
List<NewsArticle> parseRss(String xml) {
  final items = RegExp(
    r'<item[\s>][\s\S]*?</item>',
    caseSensitive: false,
  ).allMatches(xml);
  return _ordered([for (final match in items) ?_fromItem(match[0]!)]);
}

NewsArticle? _fromItem(String item) {
  final title = _tag(item, 'title');
  final link = _tag(item, 'link');
  // The feed is third-party input: only http(s) links are ever opened.
  if (title.isEmpty || !_isWebLink(link)) return null;
  return NewsArticle(
    title: title,
    link: link,
    summary: _trim(_tag(item, 'description'), summaryLimit),
    published: parseRfc822(_tag(item, 'pubDate')),
  );
}

/// Newest first; a story updated in place can appear twice, so the first
/// copy of each link wins.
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

/// The text of one tag, CDATA unwrapped, tags stripped, entities decoded.
String _tag(String xml, String name) {
  final match = RegExp(
    '<$name[^>]*>([\\s\\S]*?)</$name>',
    caseSensitive: false,
  ).firstMatch(xml);
  if (match == null) return '';
  var inner = match[1]!;
  final cdata = RegExp(r'^\s*<!\[CDATA\[([\s\S]*?)\]\]>\s*$').firstMatch(inner);
  if (cdata != null) inner = cdata[1]!;
  return decodeEntities(inner.replaceAll(RegExp('<[^>]+>'), ' '));
}

const Map<String, String> _entities = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'nbsp': ' ',
};

/// HTML entities decoded and whitespace collapsed.
String decodeEntities(String text) => text
    .replaceAllMapped(RegExp(r'&(#x?[0-9a-fA-F]+|[a-zA-Z]+);'), (match) {
      final code = match[1]!;
      final named = _entities[code];
      if (named != null) return named;
      if (code.startsWith('#')) {
        final number = code.length > 1 && (code[1] == 'x' || code[1] == 'X')
            ? int.tryParse(code.substring(2), radix: 16)
            : int.tryParse(code.substring(1));
        if (number != null && number > 0 && number <= 0x10FFFF) {
          return String.fromCharCode(number);
        }
      }
      return match[0]!;
    })
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Cut at a word boundary, not mid-word.
String _trim(String text, int limit) {
  if (text.length <= limit) return text;
  final cut = text.substring(0, limit);
  final space = cut.lastIndexOf(' ');
  final kept = space > limit * 0.6 ? cut.substring(0, space) : cut;
  return '${kept.replaceAll(RegExp(r'[,;:.\s]+$'), '')}…';
}

const List<String> _months = [
  'jan',
  'feb',
  'mar',
  'apr',
  'may',
  'jun',
  'jul',
  'aug',
  'sep',
  'oct',
  'nov',
  'dec',
];

/// An RSS date: "Fri, 06 Nov 2026 15:29:42 +0530". `HttpDate` reads only
/// GMT, and Indian feeds write +0530.
DateTime? parseRfc822(String raw) {
  final match = RegExp(
    r'(\d{1,2})\s+([A-Za-z]{3})[a-z]*\s+(\d{4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|GMT|UTC|UT|Z)?',
  ).firstMatch(raw);
  if (match == null) return null;
  final month = _months.indexOf(match[2]!.toLowerCase()) + 1;
  if (month == 0) return null;
  final utc = DateTime.utc(
    int.parse(match[3]!),
    month,
    int.parse(match[1]!),
    int.parse(match[4]!),
    int.parse(match[5]!),
    int.tryParse(match[6] ?? '') ?? 0,
  );
  final zone = match[7];
  if (zone == null || !RegExp(r'^[+-]\d{4}$').hasMatch(zone)) return utc;
  final sign = zone.startsWith('-') ? -1 : 1;
  final offset = Duration(
    hours: int.parse(zone.substring(1, 3)),
    minutes: int.parse(zone.substring(3, 5)),
  );
  // 15:29 at +0530 is 09:59 UTC.
  return sign > 0 ? utc.subtract(offset) : utc.add(offset);
}
