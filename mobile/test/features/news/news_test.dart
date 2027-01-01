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

NewsArticle story(String title, {String summary = ''}) => NewsArticle(
  title: title,
  link: 'https://example.com/${title.hashCode}',
  summary: summary,
);

void main() {
  group('parseNewsJson', () {
    test('reads a whole article in the website shape', () {
      final article = parseNewsJson({
        'articles': [
          {
            'slug': 'alpha-tech-ipo-opens-abc123',
            'title': ' Alpha Tech IPO opens ',
            'summary': 'Bidding starts today.',
            'body': ['First paragraph.', '', 'Second paragraph.', 7],
            'company': 'Alpha Tech Limited',
            'ipoSlug': 'alpha-tech',
            'url':
                'https://investor.socialriser.com/news/alpha-tech-ipo-opens-abc123',
            'link':
                'https://investor.socialriser.com/news/alpha-tech-ipo-opens-abc123',
            'image':
                'https://investor.socialriser.com/news/alpha-tech-ipo-opens-abc123/opengraph-image',
            'published': '2026-11-07T03:30:00.000Z',
          },
        ],
      }).single;
      expect(article.title, 'Alpha Tech IPO opens');
      expect(article.slug, 'alpha-tech-ipo-opens-abc123');
      expect(article.body, ['First paragraph.', 'Second paragraph.']);
      expect(article.ipoSlug, 'alpha-tech');
      expect(article.image, endsWith('/opengraph-image'));
      expect(article.published, DateTime.utc(2026, 11, 7, 3, 30));
    });

    test('skips bad entries and still reads a 1.0.0 cached copy', () {
      final articles = parseNewsJson({
        'articles': [
          {'title': 'Old cache', 'link': 'https://x.com/a'},
          {'title': 'No link'},
          {'title': 'Bad', 'url': 'ftp://x.com'},
          {'title': 'Bad image', 'url': 'https://x.com/b', 'image': 'data:x'},
          'junk',
        ],
      });
      expect(articles.map((a) => a.title), ['Old cache', 'Bad image']);
      expect(articles.first.body, isEmpty);
      expect(articles.last.image, isNull);
      expect(parseNewsJson('not json'), isEmpty);
    });

    test('reads an AI photo with its branded card to fall back to', () {
      final article = parseNewsJson({
        'articles': [
          {
            'title': 'Photo story',
            'url': 'https://x.com/news/a',
            'image':
                'https://db.supabase.co/storage/v1/object/public/news-images/a.jpg',
            'card': 'https://x.com/news/a/opengraph-image',
            'aiImage': true,
          },
          {
            'title': 'Card story',
            'url': 'https://x.com/news/b',
            'image': 'https://x.com/news/b/opengraph-image',
            'aiImage': 'yes',
          },
        ],
      });
      expect(articles(article, 'Photo story').aiImage, isTrue);
      expect(
        articles(article, 'Photo story').card,
        endsWith('/opengraph-image'),
      );
      // Only a real `true` counts: anything else shows as a plain card.
      expect(articles(article, 'Card story').aiImage, isFalse);
      expect(articles(article, 'Card story').card, isNull);
    });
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

    test('the IPO the writer linked wins over the name', () {
      const ipo = Ipo(slug: 'alpha-tech', name: 'Alpha Tech Limited');
      const linked = NewsArticle(
        title: 'Strong demand on day two',
        link: 'https://x.com/1',
        ipoSlug: 'alpha-tech',
      );
      const other = NewsArticle(
        title: 'Alpha Tech mentioned in a story about another issue',
        link: 'https://x.com/2',
        ipoSlug: 'beta-foods',
      );
      expect(matchNews([linked, other], ipo), [linked]);
    });

    test('a long lead word is enough alone', () {
      const ipo = Ipo(slug: 'x', name: 'Sitaram Denims India Limited');
      expect(matchNews([story('Sitaram files papers')], ipo), hasLength(1));
    });

    test('a place named in passing is not the company', () {
      const ipo = Ipo(slug: 'gvf', name: 'Gujarat Victory Forgings Limited');
      const jakson = NewsArticle(
        title: 'Jakson Powergen files papers',
        summary: 'Plants in Gujarat support production.',
        link: 'https://x.com/3',
      );
      expect(matchNews([jakson, story('Gujarat IPOs grow')], ipo), isEmpty);
      expect(
        matchNews([story('Gujarat Victory Forgings IPO opens')], ipo),
        hasLength(1),
      );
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

    test('companies in the news: with none live, the linked others', () {
      final linked = NewsArticle(
        title: 'A strong debut',
        link: 'https://x.com/linked',
        ipoSlug: listedIpo().slug,
      );
      final companies = companiesInTheNews(
        // The second only names the company; that is not enough here.
        [linked, story('Gamma Steel prices rise')],
        [openMainboard(), listedIpo()],
      );
      expect(companies.map((c) => (c.ipo.slug, c.articles.length)), [
        ('gamma-steel', 1),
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
        clock: () => now,
      );
      when(() => local.write(any(), any())).thenAnswer((_) async {});
    });

    test('reads the website and saves what it got', () async {
      when(() => remote.fetch()).thenAnswer((_) async => fresh);
      final result = await repository.getNews();
      final feed = (result as Ok<NewsFeed>).value;
      expect(feed.articles, fresh);
      expect(feed.fromCache, isFalse);
      verify(() => local.write(fresh, now)).called(1);
    });

    test('offline, the saved articles, marked as such', () async {
      when(() => remote.fetch()).thenThrow(const NetworkException('x'));
      when(() => local.read()).thenReturn((articles: fresh, savedAt: now));
      final feed = ((await repository.getNews()) as Ok<NewsFeed>).value;
      expect(feed.fromCache, isTrue);
    });

    test('offline with nothing saved is a failure', () async {
      when(() => remote.fetch()).thenThrow(const NetworkException('x'));
      when(() => local.read()).thenReturn(null);
      final result = await repository.getNews();
      expect((result as Err<NewsFeed>).failure, isA<NetworkFailure>());
    });
  });
}

NewsArticle articles(List<NewsArticle> list, String title) =>
    list.firstWhere((a) => a.title == title);
