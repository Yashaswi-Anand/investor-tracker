import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/domain/entities/gmp_visibility.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/domain/usecases/ipo_list_rules.dart';
import 'package:investor/features/ipo/presentation/pages/ipo_detail_page.dart';
import 'package:investor/features/ipo/presentation/providers/ipo_providers.dart';
import 'package:investor/features/ipo/presentation/widgets/hot_ipo_slide.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_card.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_ui.dart';
import 'package:investor/l10n/gen/app_localizations.dart';

import '../../../helpers/ipo_fixtures.dart';
import '../../../helpers/test_app.dart';
import 'ipo_pages_test.dart' show go, now, repo;

Future<void> pumpWith(
  WidgetTester tester,
  GmpVisibility visibility, {
  FakeIpoRepository? ipos,
}) => pumpInvestorApp(
  tester,
  config: const AppConfig(),
  now: now,
  ipoRepository: ipos ?? repo(),
  gmpVisibility: visibility,
);

/// The names in the Home top card titled [title], top to bottom.
List<String> topCardNames(WidgetTester tester, String title) {
  final card = find
      .ancestor(of: find.text(title), matching: find.byType(Card))
      .first;
  return [
    for (final tile in tester.widgetList<ListTile>(
      find.descendant(of: card, matching: find.byType(ListTile)),
    ))
      (tile.title! as Text).data!,
  ];
}

Finder inCards(Finder finder) =>
    find.descendant(of: find.byType(IpoCard), matching: finder);

/// An open SME issue far more subscribed than the mainboard one in [repo].
Ipo busySme() => Ipo(
  slug: 'delta-agro',
  name: 'Delta Agro Limited',
  shortName: 'Delta Agro',
  board: IpoBoard.sme,
  status: IpoStatus.open,
  priceBandHigh: 50,
  lotSize: 2000,
  subscriptionTotal: 50,
  openDate: d('2026-11-06'),
  closeDate: d('2026-11-10'),
);

/// The site owner's "Replace GMP with subscription" switches, page by page.
void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view
      ..physicalSize = const Size(2400, 4200)
      ..devicePixelRatio = 3;
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  testWidgets('every switch on: home shows subscription, never GMP', (
    tester,
  ) async {
    await pumpWith(tester, GmpVisibility.all);

    // The carousel: the open issue leads on subscription.
    expect(find.byType(HotIpoCard), findsWidgets);
    expect(find.text('MOST SUBSCRIBED'), findsOneWidget);
    expect(find.text('HIGH GMP'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(HotIpoCard),
        matching: find.text('2.10x'),
      ),
      findsOneWidget,
    );

    // The summary card: the most subscribed issue in place of top GMP.
    expect(find.text('Top subscribed'), findsOneWidget);
    expect(find.text('Top GMP'), findsNothing);

    // The cards: a subscription stat, no GMP stat or trend.
    expect(find.byType(IpoCard), findsWidgets);
    expect(find.byType(GmpValue), findsNothing);
    expect(find.byType(Sparkline), findsNothing);
    expect(find.text('GMP'), findsNothing);
    expect(find.textContaining('since yesterday'), findsNothing);
    expect(find.byType(SubscriptionValue), findsWidgets);
  });

  testWidgets('the carousel holds open and upcoming issues only', (
    tester,
  ) async {
    await pumpWith(tester, GmpVisibility.all);
    final slides = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(hotIposProvider);
    expect(slides.map((ipo) => ipo.status).toSet(), {
      IpoStatus.open,
      IpoStatus.upcoming,
    });
  });

  testWidgets('an upcoming slide says so, with no rating or subscription', (
    tester,
  ) async {
    await pumpWith(
      tester,
      GmpVisibility.all,
      ipos: FakeIpoRepository(ipos: [upcomingSme(), listedIpo()]),
    );
    Finder onSlide(Finder f) =>
        find.descendant(of: find.byType(HotIpoCard), matching: f);
    expect(find.byType(HotIpoCard), findsOneWidget);
    expect(onSlide(find.text('UPCOMING')), findsOneWidget);
    expect(onSlide(find.text('MOST SUBSCRIBED')), findsNothing);
    expect(onSlide(find.text('SUBSCRIPTION')), findsNothing);
    expect(onSlide(find.text('—')), findsNothing);
  });

  for (final width in [360.0, 412.0]) {
    testWidgets('an upcoming slide fits a ${width.toInt()} px phone', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 900);
      await pumpWith(
        tester,
        GmpVisibility.all,
        ipos: FakeIpoRepository(ipos: [upcomingSme()]),
      );
      expect(find.byType(HotIpoCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('only the leading slide says Most subscribed', (tester) async {
    await pumpWith(
      tester,
      GmpVisibility.all,
      ipos: FakeIpoRepository(ipos: [openMainboard(), busySme()]),
    );
    final pager = find.ancestor(
      of: find.byType(HotIpoCard).first,
      matching: find.byType(PageView),
    );
    final said = <String, bool>{};
    for (var i = 0; i < 2; i++) {
      for (final card in tester.widgetList<HotIpoCard>(
        find.byType(HotIpoCard, skipOffstage: false),
      )) {
        said[card.ipo.slug] = card.mostSubscribed;
      }
      await tester.drag(pager, const Offset(-500, 0));
      await tester.pumpAndSettle();
    }
    expect(said, {'delta-agro': true, 'alpha-tech': false});
  });

  // Every language, on narrow phones: the label is long in some of them.
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the leading slide fits in $locale', (tester) async {
      for (final width in [320.0, 360.0]) {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(width, 700);
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Center(
              child: SizedBox(
                width: width - 32,
                height: 172,
                child: HotIpoCard(
                  ipo: busySme(),
                  countdown: '2 days left',
                  hideGmp: true,
                  mostSubscribed: true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$width');
      }
    });
  }

  testWidgets('every switch off: home still shows GMP', (tester) async {
    await pumpWith(tester, GmpVisibility.none);
    expect(find.text('HIGH GMP'), findsWidgets);
    expect(find.text('Top GMP'), findsOneWidget);
    expect(find.byType(GmpValue), findsWidgets);
    expect(find.byType(SubscriptionValue), findsNothing);
  });

  testWidgets('the carousel switch changes the carousel only', (tester) async {
    await pumpWith(tester, const GmpVisibility(carousel: true));
    expect(find.text('MOST SUBSCRIBED'), findsOneWidget);
    expect(find.text('HIGH GMP'), findsNothing);
    // Top card and cards untouched.
    expect(find.text('Top GMP'), findsOneWidget);
    expect(find.text('Top subscribed'), findsNothing);
    expect(inCards(find.byType(GmpValue)), findsWidgets);
    expect(inCards(find.byType(SubscriptionValue)), findsNothing);
  });

  testWidgets('the home switch changes the top card and home cards only', (
    tester,
  ) async {
    await pumpWith(tester, const GmpVisibility(home: true));
    expect(find.text('Top subscribed'), findsOneWidget);
    expect(find.text('Top GMP'), findsNothing);
    expect(inCards(find.byType(GmpValue)), findsNothing);
    expect(inCards(find.byType(SubscriptionValue)), findsWidgets);
    expect(find.byType(Sparkline), findsNothing);
    // The carousel keeps GMP.
    expect(find.text('HIGH GMP'), findsWidgets);
    expect(find.text('MOST SUBSCRIBED'), findsNothing);

    // The IPO list's cards follow their own switch, which is off.
    await go(tester, '/ipo');
    expect(inCards(find.byType(GmpValue)), findsWidgets);
    expect(inCards(find.byType(SubscriptionValue)), findsNothing);
  });

  testWidgets('the IPO list switch changes the list only', (tester) async {
    await pumpWith(tester, const GmpVisibility(ipoList: true));
    // Home untouched.
    expect(find.text('Top GMP'), findsOneWidget);
    expect(find.text('HIGH GMP'), findsWidgets);
    expect(inCards(find.byType(GmpValue)), findsWidgets);

    await go(tester, '/ipo');
    expect(inCards(find.byType(GmpValue)), findsNothing);
    expect(inCards(find.byType(SubscriptionValue)), findsWidgets);
    expect(find.byType(Sparkline), findsNothing);

    await tester.tap(find.byKey(const ValueKey('ipo-sort-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sort-gmp')), findsNothing);
    expect(find.byKey(const ValueKey('sort-gmpPercent')), findsNothing);
    expect(find.byKey(const ValueKey('sort-live')), findsOneWidget);
    expect(find.byKey(const ValueKey('sort-subscription')), findsOneWidget);
  });

  testWidgets('without the IPO list switch, the GMP sorts are offered', (
    tester,
  ) async {
    await pumpWith(
      tester,
      const GmpVisibility(home: true, carousel: true, ipoDetail: true),
    );
    await go(tester, '/ipo');
    await tester.tap(find.byKey(const ValueKey('ipo-sort-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sort-gmp')), findsOneWidget);
    expect(find.byKey(const ValueKey('sort-gmpPercent')), findsOneWidget);
  });

  testWidgets('a GMP sort chosen before the switch orders by live instead', (
    tester,
  ) async {
    await pumpWith(
      tester,
      const GmpVisibility(ipoList: true),
      ipos: FakeIpoRepository(
        // By GMP %, Beta Foods (12.8%) would lead Alpha Tech (10%).
        ipos: [openMainboard(), upcomingSme(), listedIpo()],
      ),
    );
    await go(tester, '/ipo');
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(ipoFilterProvider.notifier).setSort(IpoSort.gmpPercent);
    await tester.pumpAndSettle();

    final order = tester
        .widgetList<IpoCard>(find.byType(IpoCard))
        .map((card) => card.ipo.slug)
        .toList();
    expect(order, ['alpha-tech', 'beta-foods', 'gamma-steel']);
    // The button says what is applied, not the hidden choice.
    expect(find.text('Live issues first'), findsOneWidget);
    expect(find.text('GMP % (high → low)'), findsNothing);
  });

  testWidgets('the detail switch hides GMP figure and history, unfetched', (
    tester,
  ) async {
    final ipos = repo();
    await pumpWith(tester, const GmpVisibility(ipoDetail: true), ipos: ipos);
    // Home untouched.
    expect(find.text('Top GMP'), findsOneWidget);

    await go(tester, '/ipo/alpha-tech');
    expect(find.byType(IpoDetailPage), findsOneWidget);
    expect(find.text('Alpha Tech Limited IPO'), findsOneWidget);
    expect(find.byType(GmpValue), findsNothing);
    expect(find.text('GMP'), findsNothing);
    expect(find.text('₹330'), findsNothing); // the GMP-based estimate

    await tester.scrollUntilVisible(find.text('Timetable'), 300);
    expect(find.text('GMP history'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('GMP chart')), findsNothing);
    expect(ipos.gmpHistoryCalls, 0);

    // Subscription heads the figures and keeps its own section.
    expect(find.byType(SubscriptionValue), findsOneWidget);
    expect(find.text('Subscription'), findsWidgets);
  });

  testWidgets('the detail keeps GMP when only the other switches are on', (
    tester,
  ) async {
    await pumpWith(
      tester,
      const GmpVisibility(home: true, carousel: true, ipoList: true),
    );
    await go(tester, '/ipo/alpha-tech');
    expect(find.byType(GmpValue), findsOneWidget);
    expect(find.text('₹330'), findsOneWidget);
    // The registrar link was taken off the page.
    expect(find.text('Registrar website'), findsNothing);
    await tester.scrollUntilVisible(find.text('GMP history'), 300);
    expect(find.bySemanticsLabel(RegExp('GMP chart, 3 days')), findsOneWidget);
  });

  group('the top card ranks its two rows highest first', () {
    testWidgets('by GMP %', (tester) async {
      // Beta Foods (SME, 12.8%) above Alpha Tech (mainboard, 10%).
      await pumpWith(tester, GmpVisibility.none);
      expect(topCardNames(tester, 'Top GMP'), ['Beta Foods', 'Alpha Tech']);
    });

    testWidgets('by subscription', (tester) async {
      await pumpWith(
        tester,
        const GmpVisibility(home: true),
        ipos: FakeIpoRepository(ipos: [openMainboard(), busySme()]),
      );
      // Delta Agro (SME, 50x) above Alpha Tech (mainboard, 2.1x).
      expect(topCardNames(tester, 'Top subscribed'), [
        'Delta Agro',
        'Alpha Tech',
      ]);
    });
  });
}
