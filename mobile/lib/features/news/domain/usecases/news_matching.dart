import '../../../ipo/domain/entities/ipo.dart';
import '../entities/news_article.dart';

/// Which headlines are about which IPO — a port of `nameTokens`,
/// `matchNews` and `companiesInTheNews` in web/lib/news-match.js
/// and web/app/news/page.jsx. Change one, change the other.

/// Words too common to identify a company on their own.
const Set<String> _stopwords = {
  'limited',
  'ltd',
  'india',
  'indian',
  'private',
  'pvt',
  'company',
  'co',
  'industries',
  'enterprises',
  'group',
  'the',
  'and',
  'of',
  'services',
  'solutions',
  'technologies',
  'tech',
  'projects',
  'international',
};

/// Places and everyday words that also start a company's name. "Plants in
/// Gujarat" is not a story about Gujarat Victory Forgings. Same list in
/// web/lib/news-match.js and scraper/news_writer.py.
const Set<String> _commonLeads = {
  'ahmedabad',
  'andhra',
  'bengal',
  'bharat',
  'bombay',
  'chennai',
  'deccan',
  'delhi',
  'gujarat',
  'himalayan',
  'hyderabad',
  'karnataka',
  'kerala',
  'kolkata',
  'madras',
  'maharashtra',
  'mumbai',
  'punjab',
  'rajasthan',
  'asset',
  'bench',
  'cloud',
  'crystal',
  'digital',
  'energy',
  'finance',
  'global',
  'german',
  'glass',
  'green',
  'mother',
  'national',
  'orient',
  'power',
  'priority',
  'purple',
  'shree',
  'shriram',
  'social',
  'steel',
};

/// The distinctive words in a company's name, in order.
///
/// "Hy-Tech Engineers Limited" → ["hy-tech", "engineers"]. Legal suffixes
/// and words that describe half the market are dropped: an article matching
/// on "Limited" would match every company there is.
List<String> nameTokens(Ipo ipo) {
  final raw = '${ipo.shortName ?? ''} ${ipo.name}'.toLowerCase();
  final words = raw
      .replaceAll(RegExp(r'[^a-z0-9\s-]'), ' ')
      .split(RegExp(r'\s+'))
      .where((word) => word.length > 2 && !_stopwords.contains(word));
  return words.toSet().toList();
}

/// Articles that are actually about [ipo].
///
/// The writer links an article to the IPO it was written about, and that
/// link wins. Otherwise the name has to appear, as below.
///
/// The leading distinctive word must appear as a whole word — substring
/// matching put "ABH" inside "abhi", and a story filed under the wrong
/// company is worse than none on a page people read before spending money.
/// A second token, where the name has one, must appear too. The first is
/// enough alone only if it is long (six letters), not an everyday word, and
/// in the headline. A name that starts with a place or an everyday word
/// needs both words in the headline.
List<NewsArticle> matchNews(Iterable<NewsArticle> articles, Ipo ipo) {
  final tokens = nameTokens(ipo);

  RegExp whole(String word) => RegExp(
    '(^|[^a-z0-9])${RegExp.escape(word)}([^a-z0-9]|\$)',
    caseSensitive: false,
  );
  final lead = tokens.isEmpty ? null : whole(tokens.first);
  final second = tokens.length > 1 ? whole(tokens[1]) : null;

  return [
    for (final article in articles)
      if (article.ipoSlug != null
          ? article.ipoSlug == ipo.slug
          : lead != null && _matches(article, lead, second, tokens.first))
        article,
  ];
}

bool _matches(
  NewsArticle article,
  RegExp lead,
  RegExp? second,
  String leadWord,
) {
  final title = article.title;
  final hay = '$title ${article.summary}';
  if (second == null) return lead.hasMatch(hay);
  if (_commonLeads.contains(leadWord)) {
    return lead.hasMatch(title) && second.hasMatch(title);
  }
  if (lead.hasMatch(hay) && second.hasMatch(hay)) return true;
  return leadWord.length >= 6 && lead.hasMatch(title);
}

/// A company with stories, for the news filter.
final class CompanyNews {
  const CompanyNews({required this.ipo, required this.articles});

  final Ipo ipo;
  final List<NewsArticle> articles;
}

/// Open and upcoming issues that have at least one story, most covered
/// first.
///
/// Live issues only: a headline about an issue that listed weeks ago is
/// history; one about an issue closing tomorrow is a reason to read. With
/// no live issue in the news the filter would vanish, so the closed and
/// listed ones take its place then, going by the writer's own link alone:
/// hundreds of old names would match a stray word. And only companies with
/// something — a filter full of names that lead to an
/// empty list is worse than a short one that always answers.
List<CompanyNews> companiesInTheNews(
  List<NewsArticle> articles,
  Iterable<Ipo> ipos,
) {
  var companies = [
    for (final ipo in ipos)
      if (ipo.status == IpoStatus.open || ipo.status == IpoStatus.upcoming)
        CompanyNews(ipo: ipo, articles: matchNews(articles, ipo)),
  ].where((company) => company.articles.isNotEmpty).toList();
  if (companies.isEmpty) {
    companies = [
      for (final ipo in ipos)
        CompanyNews(
          ipo: ipo,
          articles: [
            for (final article in articles)
              if (article.ipoSlug == ipo.slug) article,
          ],
        ),
    ].where((company) => company.articles.isNotEmpty).toList();
  }
  companies.sort((a, b) {
    final byCount = b.articles.length.compareTo(a.articles.length);
    return byCount != 0
        ? byCount
        : a.ipo.displayName.compareTo(b.ipo.displayName);
  });
  return companies;
}
