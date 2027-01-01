import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/presentation/widgets/banner_carousel.dart';
import 'package:investor/features/home/presentation/pages/home_page.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/domain/usecases/ipo_list_rules.dart';
import 'package:investor/features/ipo/presentation/widgets/home_ipo_sections.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_card.dart';
import 'package:investor/features/news/presentation/widgets/news_sections.dart';

import '../../helpers/ipo_fixtures.dart';
import '../../helpers/test_app.dart';

final now = DateTime.utc(2026, 11, 8, 6);

Ipo listed(
  String name, {
  String date = '2026-11-03',
  double? price = 138,
  double? gain = 15,
}) => Ipo(
  slug: name.toLowerCase(),
  name: '$name Limited',
  shortName: name,
  status: IpoStatus.listed,
  priceBandHigh: 120,
  listingDate: d(date),
  listingPrice: price,
  listingGainPct: gain,
);

Future<void> pump(WidgetTester tester, List<Ipo> ipos) => pumpInvestorApp(
  tester,
  config: const AppConfig(),
  now: now,
  ipoRepository: FakeIpoRepository(ipos: ipos),
);

void main() {
  group('RecentlyListed', () {
    test('the newest ten, latest day first', () {
      final result = const RecentlyListed()([
        for (var i = 1; i <= 12; i++)
          listed('N$i', date: '2026-10-${'$i'.padLeft(2, '0')}'),
      ]);
      expect(result, hasLength(10));
      expect(result.first.displayName, 'N12');
      expect(result.last.displayName, 'N3');
    });

    test('leaves out the unlisted and those with no price yet', () {
      final result = const RecentlyListed()([
        openMainboard(),
        upcomingSme(),
        listed('Waiting', date: '2026-11-06', price: null, gain: null),
        listed('Priced'),
      ]);
      expect(result.map((ipo) => ipo.displayName), ['Priced']);
    });
  });

  group('Home', () {
    setUp(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..physicalSize = const Size(1080, 12000)
        ..devicePixelRatio = 3;
    });
    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..resetPhysicalSize()
        ..resetDevicePixelRatio();
    });

    Finder inCard(String text) => find.descendant(
      of: find.byType(ListedIpoCard),
      matching: find.text(text),
    );

    testWidgets('a gain, with the date and both prices', (tester) async {
      await pump(tester, [openMainboard(), listed('Gamma')]);
      expect(find.text('Recently listed'), findsOneWidget);
      for (final text in [
        'Gamma',
        'Listed 3 Nov 2026  ·  Mainboard',
        '₹138',
        '₹120',
        'LISTING GAIN',
        '+15.0%',
        '+₹18',
      ]) {
        expect(inCard(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('a loss is called a loss', (tester) async {
      await pump(tester, [listed('Delta', price: 90, gain: -25)]);
      expect(inCard('LISTING LOSS'), findsOneWidget);
      expect(inCard('−25.0%'), findsOneWidget);
      expect(inCard('−₹30'), findsOneWidget);
    });

    testWidgets('a flat listing is as tall as the others', (tester) async {
      await pump(tester, [
        listed('Gamma'),
        listed('Zeta', price: 120, gain: 0),
      ]);
      final cards = find.byType(ListedIpoCard);
      expect(tester.getSize(cards.at(0)), tester.getSize(cards.at(1)));
      expect(inCard('0.0%'), findsOneWidget);
      expect(inCard('₹0'), findsOneWidget);
    });

    testWidgets('sits under the IPO list and above the news', (tester) async {
      const order = HomeSectionIds.defaults;
      final at = order.indexOf(HomeSectionIds.recentlyListed);
      expect(order[at - 1], HomeSectionIds.liveIpos);
      expect(order[at + 1], HomeSectionIds.news);

      await pump(tester, [openMainboard(), listed('Gamma')]);
      double top(Type type) => tester.getTopLeft(find.byType(type)).dy;
      expect(top(LiveIposSection), lessThan(top(RecentlyListedSection)));
      expect(top(RecentlyListedSection), lessThan(top(HomeNewsSection)));
    });

    List<String> slides(WidgetTester tester) => [
      for (final slide
          in tester.widget<BannerCarousel>(find.byType(BannerCarousel)).slides)
        slide.id,
    ];

    testWidgets('the carousel shows four listings when nothing is live', (
      tester,
    ) async {
      await pump(tester, [
        for (var i = 1; i <= 6; i++) listed('N$i', date: '2026-10-0$i'),
      ]);
      expect(slides(tester), [for (var i = 6; i > 2; i--) 'listed-n$i']);
    });

    testWidgets('and none of them once an issue is open or upcoming', (
      tester,
    ) async {
      await pump(tester, [upcomingSme(), listed('Gamma')]);
      expect(slides(tester), ['hot-beta-foods']);
    });

    testWidgets('nothing listed, no heading', (tester) async {
      await pump(tester, [openMainboard()]);
      expect(find.text('Recently listed'), findsNothing);
    });

    testWidgets('fits large text on a narrow phone', (tester) async {
      final platform = TestWidgetsFlutterBinding.instance.platformDispatcher
        ..textScaleFactorTestValue = 1.6;
      platform.views.first.physicalSize = const Size(960, 12000);
      addTearDown(platform.clearTextScaleFactorTestValue);
      await pump(tester, [
        listed('A Company With A Very Long Name Indeed'),
        listed('Beta', price: 12345.65, gain: 1234.5),
      ]);
      expect(tester.takeException(), isNull);
      expect(find.byType(ListedIpoCard), findsNWidgets(2));
    });
  });
}
