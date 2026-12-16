import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/router/app_router.dart';
import 'package:investor/core/widgets/skeleton.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/presentation/pages/ipo_detail_page.dart';
import 'package:investor/features/ipo/presentation/pages/ipo_list_page.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_card.dart';

import '../../../helpers/ipo_fixtures.dart';
import '../../../helpers/test_app.dart';

final now = DateTime.utc(2026, 11, 8, 6);

FakeIpoRepository repo({bool fromCache = false}) => FakeIpoRepository(
  ipos: [openMainboard(), upcomingSme(), listedIpo()],
  fromCache: fromCache,
  gmpHistory: {
    'alpha-tech': [
      GmpPoint(gmp: 20, recordedAt: DateTime.utc(2026, 11, 6, 6)),
      GmpPoint(gmp: 24, recordedAt: DateTime.utc(2026, 11, 7, 6)),
      GmpPoint(gmp: 30, recordedAt: DateTime.utc(2026, 11, 8, 6)),
    ],
  },
  snapshots: [
    GmpSnapshot(
      slug: 'alpha-tech',
      gmp: 24,
      recordedAt: DateTime.utc(2026, 11, 7, 6),
    ),
    GmpSnapshot(
      slug: 'alpha-tech',
      gmp: 30,
      recordedAt: DateTime.utc(2026, 11, 8, 6),
    ),
  ],
);

/// Opens the filter sheet, ticks the options with these keys, and shows.
Future<void> chooseInSheet(WidgetTester tester, List<String> keys) async {
  await tester.tap(find.byKey(const ValueKey('ipo-filters-button')));
  await tester.pumpAndSettle();
  for (final key in keys) {
    final option = find.byKey(ValueKey(key));
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pump();
  }
  await tester.tap(find.byKey(const ValueKey('filter-show')));
}

Future<void> go(WidgetTester tester, String location) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  container.read(routerProvider).go(location);
  await tester.pumpAndSettle();
}

void main() {
  // Tall enough that all three cards are built, and wide enough for the
  // chip rows: the test font draws every glyph as a wide box.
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

  testWidgets('home shows the live summary and the live list', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(),
    );
    expect(find.text('Open now'), findsOneWidget);
    expect(find.text('Next: Beta Foods'), findsOneWidget);
    expect(find.text('Top GMP'), findsOneWidget);
    expect(find.byType(IpoCard), findsWidgets);
  });

  testWidgets('pulling the IPO list down shows skeletons, then the list', (
    tester,
  ) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(),
    );
    await tester.tap(find.text('IPOs').last);
    await tester.pumpAndSettle();
    await tester.fling(find.byType(IpoCard).first, const Offset(0, 400), 1000);
    await tester.pump();
    // The indicator settles, the refresh starts, the cross-fade runs;
    // all inside the skeleton's minimum time.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(IpoListSkeleton), findsOneWidget);
    expect(find.byType(IpoCard), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(IpoListSkeleton), findsNothing);
    expect(find.byType(IpoCard), findsNWidgets(3));
  });

  testWidgets('scrolling down the IPO list never refreshes it', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: FakeIpoRepository(
        ipos: [
          for (var i = 0; i < 30; i++)
            openMainboard(slug: 'co-$i', name: 'Company $i'),
        ],
      ),
    );
    await tester.tap(find.text('IPOs').last);
    await tester.pumpAndSettle();
    final list = find
        .descendant(
          of: find.byType(IpoListPage),
          matching: find.byType(Scrollable),
        )
        .first;
    // One fling down from the very top: the gesture that used to arm the
    // hidden refresh and throw the reader back to the top.
    await tester.fling(list, const Offset(0, -600), 2000);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(IpoListSkeleton), findsNothing);
    await tester.pumpAndSettle();
    expect(
      tester.state<ScrollableState>(list).position.pixels,
      greaterThan(800),
    );
  });

  testWidgets('opening the tab and changing a filter show skeletons first', (
    tester,
  ) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(),
    );
    await tester.tap(find.text('IPOs').last);
    await tester.pump();
    // The list is already loaded from Home; the tab still opens on
    // skeletons so it never just pops in.
    expect(find.byType(IpoCardSkeleton), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.byType(IpoCard), findsNWidgets(3));
    await chooseInSheet(tester, ['filter-board-sme']);
    await tester.pump();
    expect(find.byType(IpoCardSkeleton), findsWidgets);
    expect(find.byType(IpoCard), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(IpoCardSkeleton), findsNothing);
    expect(find.byType(IpoCard), findsOneWidget);
  });

  testWidgets('the IPO tab filters by status and board', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(),
    );
    await tester.tap(find.text('IPOs').last);
    await tester.pumpAndSettle();
    expect(find.byType(IpoListPage), findsOneWidget);
    expect(find.byType(IpoCard), findsNWidgets(3));

    await chooseInSheet(tester, ['filter-board-sme']);
    await tester.pumpAndSettle();
    expect(find.byType(IpoCard), findsOneWidget);
    expect(find.text('Beta Foods'), findsOneWidget);
    // The badge counts the filter, and its chip takes it off again.
    expect(find.text('1 of 3 IPOs'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove SME'));
    await tester.pumpAndSettle();
    expect(find.byType(IpoCard), findsNWidgets(3));

    // Two statuses are their union.
    await chooseInSheet(tester, ['filter-status-open', 'filter-status-listed']);
    await tester.pumpAndSettle();
    expect(find.text('Gamma Steel'), findsOneWidget);
    expect(find.text('Alpha Tech'), findsOneWidget);
    expect(find.text('Beta Foods'), findsNothing);

    // Reset in the sheet clears them.
    await tester.tap(find.byKey(const ValueKey('ipo-filters-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('filter-show')));
    await tester.pumpAndSettle();
    expect(find.byType(IpoCard), findsNWidgets(3));
  });

  testWidgets('the sort sheet reorders the list', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(),
    );
    await go(tester, '/ipo');
    await tester.tap(find.byKey(const ValueKey('ipo-sort-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sort-name')));
    await tester.pumpAndSettle();
    expect(find.text('Company (A → Z)'), findsOneWidget);
    final names = tester
        .widgetList<IpoCard>(find.byType(IpoCard))
        .map((card) => card.ipo.slug)
        .toList();
    expect(names, ['alpha-tech', 'beta-foods', 'gamma-steel']);
  });

  testWidgets('search narrows the list and can be cleared', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(),
    );
    await go(tester, '/ipo');
    await tester.enterText(find.byType(TextField), 'gamma');
    await tester.pumpAndSettle();
    expect(find.byType(IpoCard), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No IPOs match these filters.'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.byType(IpoCard), findsNWidgets(3));
  });

  testWidgets('the list says when it is the saved copy', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(fromCache: true),
    );
    await go(tester, '/ipo');
    expect(
      find.textContaining('Offline. Showing the list saved'),
      findsOneWidget,
    );
  });

  testWidgets('an IPO the admin hid is in no list and has no page', (
    tester,
  ) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(),
      hiddenIpos: const {'beta-foods'},
    );
    await go(tester, '/ipo');
    expect(find.text('Alpha Tech'), findsWidgets);
    expect(find.text('Beta Foods'), findsNothing);

    // An old link or alert to it lands on "not in our list".
    await go(tester, '/ipo/beta-foods');
    expect(find.text("This IPO isn't in our list."), findsOneWidget);
    expect(find.text('Beta Foods'), findsNothing);
  });

  testWidgets('a card opens the detail with every section', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(),
    );
    await go(tester, '/ipo');
    await tester.tap(find.text('Alpha Tech'));
    await tester.pumpAndSettle();

    expect(find.byType(IpoDetailPage), findsOneWidget);
    expect(find.text('Alpha Tech Limited IPO'), findsOneWidget);
    expect(find.text('₹285 – ₹300'), findsWidgets);
    expect(find.text('₹330'), findsOneWidget); // estimated listing
    expect(find.textContaining('2 days left'), findsWidgets);
    expect(find.text('Timetable'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Application sizes'), 300);
    expect(find.text('₹1,95,000'), findsOneWidget); // most retail can bid

    await tester.scrollUntilVisible(find.text('GMP history'), 300);
    expect(find.bySemanticsLabel(RegExp('GMP chart, 3 days')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Subscription'), 300);
    // The bars count up once scrolled into view; let them finish.
    await tester.pumpAndSettle();
    expect(find.text('2.10x'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Chance of allotment'), 300);
    expect(find.text('1 : 2'), findsOneWidget); // retail 1.5x on the gauge
  });

  testWidgets('a link to an IPO opens it directly, past onboarding', (
    tester,
  ) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      onboardingSeen: false,
      ipoRepository: repo(),
    );
    await go(tester, '/ipo/beta-foods');
    expect(find.text('Beta Foods Limited IPO'), findsOneWidget);
    // SME: two lots, so ₹2,25,600 and the note that says why.
    expect(find.text('₹2,25,600'), findsWidgets);
    expect(find.text('2 lots · 2,400 shares'), findsWidgets);
  });

  testWidgets('an unknown IPO says so and offers the website', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repo(),
    );
    await go(tester, '/ipo/no-such-issue');
    expect(find.text("This IPO isn't in our list."), findsOneWidget);
    expect(find.text('Open in browser'), findsOneWidget);
  });

  testWidgets('home says when IPOs failed and retries on tap', (tester) async {
    final repository = FakeIpoRepository(fail: true);
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: repository,
    );
    expect(
      find.text('No connection. Check your internet and try again.'),
      findsOneWidget,
    );
    repository
      ..fail = false
      ..ipos = [openMainboard()];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(IpoCard), findsWidgets);
  });

  testWidgets('offline with nothing saved offers a retry', (tester) async {
    await pumpInvestorApp(
      tester,
      config: const AppConfig(),
      now: now,
      ipoRepository: FakeIpoRepository(fail: true),
    );
    await go(tester, '/ipo');
    expect(
      find.text('No connection. Check your internet and try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
  });
}
