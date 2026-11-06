import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/router/app_router.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/news/domain/entities/news_article.dart';
import 'package:investor/features/news/presentation/widgets/news_tile.dart';

import '../../helpers/ipo_fixtures.dart';
import '../../helpers/test_app.dart';

final now = DateTime.utc(2026, 11, 8, 6);

final articles = [
  NewsArticle(
    title: 'Alpha Tech IPO subscribed 3 times on day two',
    link: 'https://example.com/a',
    summary: 'Retail demand led.',
    published: now.subtract(const Duration(hours: 2)),
  ),
  NewsArticle(
    title: 'Beta Foods SME IPO opens next week',
    link: 'https://example.com/b',
    published: now.subtract(const Duration(hours: 5)),
  ),
  NewsArticle(
    title: 'Sebi tightens SME listing rules',
    link: 'https://example.com/c',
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

  testWidgets('the News tab lists headlines with age and credit', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('News').last);
    await tester.pumpAndSettle();
    expect(find.byType(NewsTile), findsNWidgets(3));
    expect(find.text('The Economic Times · 2 hours ago'), findsOneWidget);
    expect(find.textContaining('remain their copyright'), findsOneWidget);
  });

  testWidgets('a company chip narrows the list to its stories', (tester) async {
    await pump(tester);
    await go(tester, '/news');
    // Alpha Tech and Beta Foods are live and in the news; Sebi's story is
    // about no company.
    await tester.tap(find.text('Alpha Tech 1'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsTile), findsOneWidget);
    expect(find.textContaining('Alpha Tech IPO subscribed'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsTile), findsNWidgets(3));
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
    expect(find.text('Headlines are unavailable right now.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
