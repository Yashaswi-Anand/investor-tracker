import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/constants/features.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/ipo/domain/usecases/ipo_list_rules.dart';
import 'package:investor/features/ipo/presentation/pages/ipo_detail_page.dart';
import 'package:investor/features/ipo/presentation/providers/ipo_providers.dart';
import 'package:investor/features/ipo/presentation/widgets/hot_ipo_slide.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_card.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_charts.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_ui.dart';

import '../../../helpers/ipo_fixtures.dart';
import '../../../helpers/test_app.dart';
import 'ipo_pages_test.dart' show go, now, repo;

/// The app as it ships: GMP switched off in the build (`Features.gmp`).
///
/// Every fixture here carries a GMP, and the site owner's switches are left
/// saying "show GMP" — neither may bring a premium, a listing estimate or a
/// GMP ranking onto any page.
Future<FakeIpoRepository> pumpShipped(
  WidgetTester tester, {
  FakeIpoRepository? ipos,
}) async {
  final repository = ipos ?? repo();
  await pumpInvestorApp(
    tester,
    config: const AppConfig(),
    now: now,
    ipoRepository: repository,
    gmpFeature: false,
    // The helper's site-owner switches default to "show GMP" and are not
    // consulted while the build has GMP off.
  );
  return repository;
}

/// Nothing on screen that reads as a grey market figure.
void expectNoGmpOnScreen() {
  expect(find.byType(GmpValue), findsNothing);
  expect(find.byType(GmpLineChart), findsNothing);
  expect(find.byType(Sparkline), findsNothing);
  expect(find.textContaining('GMP'), findsNothing);
  expect(find.textContaining('since yesterday'), findsNothing);
}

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

  test('the fixtures do carry a GMP, so its absence is the app hiding it', () {
    expect(Features.gmp, isFalse);
    expect(openMainboard().gmp, isNotNull);
    expect(openMainboard().estimatedListing, isNotNull);
  });

  testWidgets('home: cards, carousel and top card show no GMP', (tester) async {
    final ipos = await pumpShipped(tester);

    expect(find.byType(IpoCard), findsWidgets);
    expectNoGmpOnScreen();
    // Subscription stands where GMP was.
    expect(find.byType(SubscriptionValue), findsWidgets);
    expect(find.text('Top subscribed'), findsOneWidget);
    expect(find.text('Top GMP'), findsNothing);
    // The carousel is ranked by subscription, not by premium.
    expect(find.byType(HotIpoCard), findsOneWidget);
    expect(find.text('MOST SUBSCRIBED'), findsOneWidget);
    expect(find.text('HIGH GMP'), findsNothing);
    // The GMP trend feed is not even asked for.
    expect(ipos.gmpSnapshotCalls, 0);
  });

  testWidgets('IPO list: no GMP on cards and no GMP sort offered', (
    tester,
  ) async {
    await pumpShipped(tester);
    await go(tester, '/ipo');

    expect(find.byType(IpoCard), findsWidgets);
    expectNoGmpOnScreen();
    expect(inCardsSubscription(), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('ipo-sort-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sort-gmp')), findsNothing);
    expect(find.byKey(const ValueKey('sort-gmpPercent')), findsNothing);
    expect(find.byKey(const ValueKey('sort-live')), findsOneWidget);
    expect(find.byKey(const ValueKey('sort-subscription')), findsOneWidget);
    expect(find.textContaining('GMP'), findsNothing);
  });

  testWidgets('a GMP sort saved from an older build orders by live instead', (
    tester,
  ) async {
    await pumpShipped(
      tester,
      // By GMP %, Beta Foods (12.8%) would lead Alpha Tech (10%).
      ipos: FakeIpoRepository(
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
    expect(find.textContaining('GMP'), findsNothing);
  });

  testWidgets('detail: no GMP, no listing estimate, no history, unfetched', (
    tester,
  ) async {
    final ipos = await pumpShipped(tester);
    await go(tester, '/ipo/alpha-tech');

    expect(find.byType(IpoDetailPage), findsOneWidget);
    expect(find.text('Alpha Tech Limited IPO'), findsOneWidget);
    expectNoGmpOnScreen();
    expect(find.text('₹330'), findsNothing); // band top + GMP
    expect(find.byType(SubscriptionValue), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Timetable'), 300);
    expectNoGmpOnScreen();
    expect(find.text('GMP history'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('GMP')), findsNothing);
    expect(ipos.gmpHistoryCalls, 0);
    expect(ipos.gmpSnapshotCalls, 0);
  });

  test('search does not match on the hidden GMP figure', () {
    // 7777 is this issue's GMP and appears nowhere else on it.
    final ipo = openMainboard(gmp: 7777);
    final found = const FilterIpos()(
      [ipo],
      const IpoFilter(query: '7777'),
      d('2026-11-08'),
    );
    // The same search does find it by a figure the reader can see.
    expect(
      const FilterIpos()(
        [ipo],
        const IpoFilter(query: '285'),
        d('2026-11-08'),
      ).ipos,
      [ipo],
    );
    expect(found.ipos, isEmpty);
  });
}

Finder inCardsSubscription() => find.descendant(
  of: find.byType(IpoCard),
  matching: find.byType(SubscriptionValue),
);
