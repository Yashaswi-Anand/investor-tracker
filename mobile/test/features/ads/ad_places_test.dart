import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/router/app_router.dart';
import 'package:investor/features/ads/ad_rules.dart';
import 'package:investor/features/ads/ad_slot.dart';
import 'package:investor/features/ads/leave_ad.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_card.dart';
import 'package:investor/features/news/domain/entities/news_article.dart';
import 'package:investor/features/news/presentation/widgets/news_tile.dart';

import '../../helpers/ipo_fixtures.dart';
import '../../helpers/test_app.dart';

final now = DateTime.utc(2026, 11, 8, 6);

final articles = [
  for (var i = 0; i < 11; i++)
    NewsArticle(
      slug: 'story-$i',
      title: 'Story $i',
      link: 'https://investor.socialriser.com/news/story-$i',
      published: now.subtract(Duration(hours: i + 1)),
      // The first one is long.
      body: [
        for (var p = 0; p < 4; p++) 'Part $p ${'x ' * (i == 0 ? 200 : 9)}',
      ],
    ),
];

Finder slot(AdPlacement placement) => find.byWidgetPredicate(
  (widget) => widget is AdSlot && widget.placement == placement,
);

double top(WidgetTester tester, Finder finder) => tester.getTopLeft(finder).dy;

Future<void> pump(WidgetTester tester, List<Ipo> ipos) => pumpInvestorApp(
  tester,
  config: const AppConfig(),
  now: now,
  ipoRepository: FakeIpoRepository(ipos: ipos),
  newsRepository: FakeNewsRepository(articles: articles),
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
      ..physicalSize = const Size(2400, 24000)
      ..devicePixelRatio = 3;
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  final three = [openMainboard(), upcomingSme(), listedIpo()];

  testWidgets('Home: one above the heading, one after the third card', (
    tester,
  ) async {
    await pump(tester, [...three, openMainboard(slug: 'fourth')]);
    expect(
      top(tester, slot(AdPlacement.homeTop)),
      lessThan(top(tester, find.text('Live and upcoming'))),
    );
    expect(slot(AdPlacement.homeList), findsOneWidget);
    final ad = top(tester, slot(AdPlacement.homeList));
    final cards = find.byType(IpoCard);
    expect(cards, findsNWidgets(4));
    expect(top(tester, cards.at(2)), lessThan(ad));
    expect(top(tester, cards.at(3)), greaterThanOrEqualTo(ad));
  });

  testWidgets('Home: no ad ends a list of three cards', (tester) async {
    await pump(tester, three);
    expect(find.byType(IpoCard), findsNWidgets(3));
    expect(slot(AdPlacement.homeList), findsNothing);
  });

  testWidgets('News: an ad after the fourth and eighth of eleven', (
    tester,
  ) async {
    await pump(tester, three);
    await go(tester, '/news');
    final ads = slot(AdPlacement.newsList);
    expect(ads, findsNWidgets(2));
    final tiles = find.byType(NewsTile);
    expect(tiles, findsNWidgets(11));
    for (final (i, after) in [3, 7].indexed) {
      final ad = top(tester, ads.at(i));
      expect(top(tester, tiles.at(after)), lessThan(ad));
      expect(top(tester, tiles.at(after + 1)), greaterThanOrEqualTo(ad));
    }
  });

  testWidgets('IPO list: an ad after the fourth of six cards', (tester) async {
    await pump(tester, [
      for (var i = 0; i < 6; i++) openMainboard(slug: 'ipo-$i'),
    ]);
    await go(tester, '/ipo');
    final ad = slot(AdPlacement.ipoCards);
    expect(ad, findsOneWidget);
    final cards = find.byType(IpoCard);
    expect(cards, findsNWidgets(6));
    expect(top(tester, cards.at(3)), lessThan(top(tester, ad)));
    expect(top(tester, cards.at(4)), greaterThanOrEqualTo(top(tester, ad)));
  });

  testWidgets('a long article has an ad between its paragraphs', (
    tester,
  ) async {
    await pump(tester, three);
    await go(tester, '/news/story-0');
    final ad = top(tester, slot(AdPlacement.articleMiddle));
    expect(top(tester, find.textContaining('Part 1')), lessThan(ad));
    expect(
      top(tester, find.textContaining('Part 2')),
      greaterThanOrEqualTo(ad),
    );
    await go(tester, '/news/story-1');
    expect(slot(AdPlacement.articleMiddle), findsNothing);
    expect(slot(AdPlacement.article), findsOneWidget);
  });

  testWidgets('Settings: one at the top, one between Help and Privacy', (
    tester,
  ) async {
    await pump(tester, three);
    await go(tester, '/settings');
    expect(
      top(tester, slot(AdPlacement.settingsTop)),
      lessThanOrEqualTo(top(tester, find.text('APPEARANCE'))),
    );
    final ad = top(tester, slot(AdPlacement.settings));
    expect(top(tester, find.text('HELP & FEEDBACK')), lessThan(ad));
    expect(top(tester, find.text('PRIVACY & DATA')), greaterThanOrEqualTo(ad));
  });

  testWidgets("an IPO's page: one after the financials, one at the end", (
    tester,
  ) async {
    final withFigures = Ipo(
      slug: 'figures',
      name: 'Figures Limited',
      status: IpoStatus.open,
      openDate: d('2026-11-06'),
      closeDate: d('2026-11-10'),
      details: const IpoDetails(
        about: 'Makes figures.',
        financials: Financials(
          periods: ['FY25', 'FY26'],
          rows: {
            'revenue': [10, 20],
          },
        ),
      ),
    );
    await pump(tester, [withFigures, ...three]);
    await go(tester, '/ipo/figures');
    final after = top(tester, slot(AdPlacement.ipoFinancials));
    expect(top(tester, find.text('Financials')), lessThan(after));
    final end = top(tester, slot(AdPlacement.ipoEnd));
    expect(end, greaterThan(after));
    expect(end, greaterThan(top(tester, find.text('Makes figures.'))));

    await go(tester, '/ipo/${three.first.slug}');
    expect(slot(AdPlacement.ipoFinancials), findsNothing);
    expect(slot(AdPlacement.ipoEnd), findsOneWidget);
  });

  testWidgets("an IPO's page is the one that watches for leaving", (
    tester,
  ) async {
    await pump(tester, three);
    expect(find.byType(LeaveAd), findsNothing);
    await go(tester, '/ipo/${three.first.slug}');
    expect(find.byType(LeaveAd), findsOneWidget);
  });

  testWidgets('seven taps on the version turn test ads on, seven more off', (
    tester,
  ) async {
    await pump(tester, three);
    await go(tester, '/settings');
    final version = find.text('App version');
    await tester.ensureVisible(version);
    await tester.pumpAndSettle();
    const on = 'Test ads are on for this phone';

    for (var i = 0; i < 6; i++) {
      await tester.tap(version);
    }
    await tester.pump();
    expect(find.text(on), findsNothing);
    await tester.tap(version);
    await tester.pumpAndSettle();
    // The message, and the line that stays under the version.
    expect(find.text(on), findsNWidgets(2));

    for (var i = 0; i < 7; i++) {
      await tester.tap(version);
    }
    await tester.pumpAndSettle();
    expect(find.text(on), findsNothing);
    expect(find.text('Test ads are off for this phone'), findsOneWidget);
  });
}
