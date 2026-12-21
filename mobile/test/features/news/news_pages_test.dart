import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/router/app_router.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/ipo/presentation/pages/ipo_detail_page.dart';
import 'package:investor/features/news/domain/entities/news_article.dart';
import 'package:investor/features/news/presentation/widgets/news_tile.dart';

import '../../helpers/ipo_fixtures.dart';
import '../../helpers/test_app.dart';

final now = DateTime.utc(2026, 11, 8, 6);

final articles = [
  NewsArticle(
    slug: 'alpha-tech-subscribed-aaa111',
    title: 'Alpha Tech IPO subscribed 3 times on day two',
    link: 'https://investor.socialriser.com/news/alpha-tech-subscribed-aaa111',
    summary: 'Retail demand led.',
    body: const [
      'Bids for Alpha Tech covered the shares on offer three times over.',
      'Retail investors made up most of the demand.',
    ],
    company: 'Alpha Tech Limited',
    ipoSlug: 'alpha-tech',
    published: now.subtract(const Duration(hours: 2)),
  ),
  NewsArticle(
    slug: 'beta-foods-opens-bbb222',
    title: 'Beta Foods SME IPO opens next week',
    link: 'https://investor.socialriser.com/news/beta-foods-opens-bbb222',
    published: now.subtract(const Duration(hours: 5)),
  ),
  NewsArticle(
    slug: 'sme-rules-ccc333',
    title: 'Sebi tightens SME listing rules',
    link: 'https://investor.socialriser.com/news/sme-rules-ccc333',
    published: now.subtract(const Duration(days: 1)),
  ),
];

Future<void> pump(WidgetTester tester, {bool failNews = false}) =>
    pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: FakeIpoRepository(
        ipos: [openMainboard(), upcomingSme(), listedIpo()],
      ),
      newsRepository: FakeNewsRepository(articles: articles, fail: failNews),
    );

Future<void> go(WidgetTester tester, String location) async {
  ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(routerProvider).go(location);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..physicalSize = const Size(2400, 6000)
      ..devicePixelRatio = 3;
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  testWidgets('the News tab lists articles with byline and age', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('News').last);
    await tester.pumpAndSettle();
    expect(find.byType(NewsTile), findsNWidgets(3));
    expect(find.text('Alpha Tech Limited · 2 hours ago'), findsOneWidget);
    expect(find.text('IPO Investor Desk · 5 hours ago'), findsOneWidget);
    // The tagline, lede and credit note are gone from this page.
    expect(find.text('Updated through the day'), findsNothing);
    expect(find.textContaining('What is happening'), findsNothing);
    expect(find.textContaining('written by IPO Investor'), findsNothing);
    expect(find.textContaining('Economic Times'), findsNothing);
  });

  testWidgets('a tile opens the whole article in the app', (tester) async {
    await pump(tester);
    await go(tester, '/news');
    await tester.tap(find.textContaining('Alpha Tech IPO subscribed'));
    await tester.pumpAndSettle();
    expect(find.textContaining('three times over'), findsOneWidget);
    // No GMP disclaimer under the story: the owner asked for it gone.
    expect(find.textContaining('grey-market indicator'), findsNothing);

    await tester.tap(find.text('View IPO details'));
    await tester.pumpAndSettle();
    expect(find.byType(IpoDetailPage), findsOneWidget);
  });

  testWidgets('an article the feed does not have offers the website', (
    tester,
  ) async {
    await pump(tester);
    await go(tester, '/news/no-such-article');
    expect(
      find.text("This article isn't available right now."),
      findsOneWidget,
    );
    expect(find.text('Open in browser'), findsOneWidget);
  });

  testWidgets('a company chip narrows the list to its stories', (tester) async {
    await pump(tester);
    await go(tester, '/news');
    // Alpha Tech and Beta Foods are live and in the news; Sebi's story is
    // about no company.
    // The chip comes first; the story's cover names the company too.
    await tester.tap(find.text('Alpha Tech').first);
    await tester.pumpAndSettle();
    expect(find.byType(NewsTile), findsOneWidget);
    expect(find.textContaining('Alpha Tech IPO subscribed'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsTile), findsNWidgets(3));
  });

  testWidgets('company chips get arrows only when they overflow', (
    tester,
  ) async {
    await pump(tester);
    await go(tester, '/news');
    // Wide screen: every chip fits, so no arrows.
    expect(find.byTooltip('Next page'), findsNothing);
    expect(find.byTooltip('Previous page'), findsNothing);

    // A narrow phone: more chips to the right, and the arrow slides there.
    tester.view.physicalSize = const Size(840, 6000);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Next page'), findsOneWidget);
    expect(find.byTooltip('Previous page'), findsNothing);
    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Previous page'), findsOneWidget);
  });

  testWidgets('home shows the latest headlines', (tester) async {
    await pump(tester);
    expect(find.text('Latest news'), findsOneWidget);
    expect(find.textContaining('Sebi tightens'), findsOneWidget);
  });

  testWidgets('an IPO shows only its own stories', (tester) async {
    await pump(tester);
    await go(tester, '/ipo/beta-foods');
    await tester.scrollUntilVisible(find.text('In the news'), 400);
    expect(find.textContaining('Beta Foods SME IPO opens'), findsOneWidget);
    expect(find.textContaining('Alpha Tech IPO subscribed'), findsNothing);
  });

  testWidgets('no news means no home section and a retry on the tab', (
    tester,
  ) async {
    await pump(tester, failNews: true);
    expect(find.text('Latest news'), findsNothing);
    await go(tester, '/news');
    expect(find.text('No news yet. Check back soon.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
