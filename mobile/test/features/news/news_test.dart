import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/errors/app_exception.dart';
import 'package:investor/core/errors/failure.dart';
import 'package:investor/core/result/result.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/news/data/datasources/news_local_data_source.dart';
import 'package:investor/features/news/data/datasources/news_parsers.dart';
import 'package:investor/features/news/data/datasources/news_remote_data_source.dart';
import 'package:investor/features/news/data/repositories/news_repository_impl.dart';
import 'package:investor/features/news/domain/entities/news_article.dart';
import 'package:investor/features/news/domain/usecases/news_matching.dart';
import 'package:investor/features/news/presentation/widgets/news_tile.dart';
import 'package:investor/l10n/gen/app_localizations_en.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/ipo_fixtures.dart';

class MockRemote extends Mock implements NewsRemoteDataSource {}

class MockLocal extends Mock implements NewsLocalDataSource {}

/// Shaped like the Economic Times feed, including its quirks: a space after
/// the CDATA, entities inside it, and a story carried twice.
const String feed = '''
<?xml version="1.0" encoding="UTF-8"?><rss version="2.0"><channel>
<title>IPOs/FPOs-Markets-Economic Times</title>
<item><title><![CDATA[Sitaram Denims India files IPO papers with Sebi]]> </title>
<description><![CDATA[Sitaram Denims India Ltd plans an IPO &amp; an OFS.]]> </description>
<link>https://economictimes.indiatimes.com/a1.cms</link>
<pubDate>Fri, 06 Nov 2026 15:29:42 +0530</pubDate></item>
<item><title>Alpha Tech IPO subscribed 3 times on day two</title>
<description><![CDATA[<p>Retail portion &#8377;300 band.</p>]]></description>
<link>https://economictimes.indiatimes.com/a2.cms</link>
<pubDate>Sat, 07 Nov 2026 09:00:00 +0530</pubDate></item>
<item><title>Bad link</title><link>javascript:alert(1)</link></item>
<item><title>Sitaram Denims India files IPO papers with Sebi</title>
<link>https://economictimes.indiatimes.com/a1.cms</link>
<pubDate>Fri, 06 Nov 2026 10:00:00 +0530</pubDate></item>
</channel></rss>''';

NewsArticle story(String title, {String summary = ''}) => NewsArticle(
  title: title,
  link: 'https://example.com/${title.hashCode}',
  summary: summary,
);

void main() {
  group('parseRss', () {
    final articles = parseRss(feed);

    test('reads items newest first, unwrapping CDATA and entities', () {
      expect(articles.map((a) => a.link), [
        'https://economictimes.indiatimes.com/a2.cms',
        'https://economictimes.indiatimes.com/a1.cms',
      ]);
      expect(
        articles.last.summary,
        'Sitaram Denims India Ltd plans an IPO & an OFS.',
      );
      expect(articles.first.summary, 'Retail portion ₹300 band.');
    });

    test('drops non-web links and repeated stories', () {
      expect(articles.where((a) => a.title == 'Bad link'), isEmpty);
      expect(articles.length, 2);
    });

    test('reads +0530 dates as the instant they name', () {
      expect(
        parseRfc822('Fri, 06 Nov 2026 15:29:42 +0530'),
        DateTime.utc(2026, 11, 6, 9, 59, 42),
      );
      expect(
        parseRfc822('Fri, 06 Nov 2026 15:29:42 GMT'),
        DateTime.utc(2026, 11, 6, 15, 29, 42),
      );
      expect(parseRfc822('yesterday'), isNull);
    });

    test('trims a long summary at a word', () {
      final long = 'word ' * 60;
      final summary = parseRss(
        '<item><title>T</title><link>https://x.com</link>'
        '<description>$long</description></item>',
      ).single.summary;
      expect(summary.length, lessThanOrEqualTo(summaryLimit + 1));
      expect(summary, endsWith('word…'));
    });
  });

  test('parseNewsJson reads the website shape and skips bad entries', () {
    final articles = parseNewsJson({
      'articles': [
        {
          'title': 'A',
          'link': 'https://x.com/a',
          'published': '2026-11-07T03:30:00.000Z',
        },
        {'title': 'No link'},
        {'title': 'Bad', 'link': 'ftp://x.com'},
        'junk',
      ],
    });
    expect(articles.single.published, DateTime.utc(2026, 11, 7, 3, 30));
    expect(parseNewsJson('not json'), isEmpty);
  });

  group('matchNews', () {
    test('needs the lead word as a whole word', () {
      const abh = Ipo(slug: 'abh', name: 'ABH Limited');
      expect(matchNews([story('Abhi Kumar on markets')], abh), isEmpty);
      expect(matchNews([story('ABH IPO opens')], abh), hasLength(1));
    });

    test('a short lead word also needs the second', () {
      const ipo = Ipo(slug: 'x', name: 'ABH Engineers Limited');
      expect(nameTokens(ipo), ['abh', 'engineers']);
      expect(matchNews([story('ABH wins order')], ipo), isEmpty);
      expect(matchNews([story('ABH Engineers IPO')], ipo), hasLength(1));
    });

    test('a long lead word is enough alone', () {
      const ipo = Ipo(slug: 'x', name: 'Sitaram Denims India Limited');
      expect(matchNews([story('Sitaram files papers')], ipo), hasLength(1));
    });

    test('companies in the news: live issues only, most covered first', () {
      final companies = companiesInTheNews(
        [
          story('Alpha Tech IPO day one'),
          story('Alpha Tech IPO day two'),
          story('Beta Foods SME IPO opens'),
          story('Gamma Steel lists at a premium'),
        ],
        [openMainboard(), upcomingSme(), listedIpo()],
      );
      expect(companies.map((c) => (c.ipo.slug, c.articles.length)), [
        ('alpha-tech', 2),
        ('beta-foods', 1),
      ]);
    });
  });

  test('newsAge reads like the website', () {
    final l10n = AppLocalizationsEn();
    final now = DateTime.utc(2026, 11, 8, 12);
    String age(Duration ago) => newsAge(l10n, now.subtract(ago), now);
    expect(age(Duration.zero), 'Just now');
    expect(age(const Duration(minutes: 12)), '12 min ago');
    expect(age(const Duration(hours: 1)), '1 hour ago');
    expect(age(const Duration(hours: 30)), '1 day ago');
    expect(age(const Duration(days: 5)), '3 Nov 2026');
  });

  group('NewsRepositoryImpl', () {
    late MockRemote remote;
    late MockLocal local;
    late NewsRepositoryImpl repository;
    final now = DateTime.utc(2026, 11, 8, 4);
    final fresh = [story('Fresh')];

    setUpAll(() => registerFallbackValue(DateTime(2000)));

    setUp(() {
      remote = MockRemote();
      local = MockLocal();
      repository = NewsRepositoryImpl(
        remote: remote,
        local: local,
        publisher: 'ET',
        publisherUrl: 'https://et.com',
        clock: () => now,
      );
      when(() => local.write(any(), any())).thenAnswer((_) async {});
    });

    test('asks the website and never bothers the publisher', () async {
      when(() => remote.fetchFromWebsite()).thenAnswer((_) async => fresh);
      final result = await repository.getNews();
      expect((result as Ok<NewsFeed>).value.articles, fresh);
      verifyNever(() => remote.fetchFromPublisher());
      verify(() => local.write(fresh, now)).called(1);
    });

    test('goes to the publisher only when the website fails', () async {
      when(
        () => remote.fetchFromWebsite(),
      ).thenThrow(const ServerException('down', statusCode: 404));
      when(() => remote.fetchFromPublisher()).thenAnswer((_) async => fresh);
      final result = await repository.getNews();
      expect((result as Ok<NewsFeed>).value.fromCache, isFalse);
    });

    test('offline, the saved headlines, marked as such', () async {
      when(
        () => remote.fetchFromWebsite(),
      ).thenThrow(const NetworkException('x'));
      when(
        () => remote.fetchFromPublisher(),
      ).thenThrow(const NetworkException('x'));
      when(() => local.read()).thenReturn((articles: fresh, savedAt: now));
      final feed = ((await repository.getNews()) as Ok<NewsFeed>).value;
      expect(feed.fromCache, isTrue);
    });

    test('offline with nothing saved is a failure', () async {
      when(
        () => remote.fetchFromWebsite(),
      ).thenThrow(const NetworkException('x'));
      when(
        () => remote.fetchFromPublisher(),
      ).thenThrow(const NetworkException('x'));
      when(() => local.read()).thenReturn(null);
      final result = await repository.getNews();
      expect((result as Err<NewsFeed>).failure, isA<NetworkFailure>());
    });
  });
}
