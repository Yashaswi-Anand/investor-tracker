import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/app_config/domain/entities/gmp_visibility.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/presentation/pages/ipo_detail_page.dart';
import 'package:investor/features/ipo/presentation/widgets/home_ipo_sections.dart';

import '../../../helpers/ipo_fixtures.dart';
import '../../../helpers/test_app.dart';
import 'hide_gmp_test.dart' show pumpWith;

/// Bidding over; "now" in these tests is 8 Nov 2026, a Sunday.
Ipo waiting(
  String name,
  String allotment, {
  IpoStatus status = IpoStatus.closed,
  IpoBoard board = IpoBoard.mainboard,
}) => Ipo(
  slug: name.toLowerCase().replaceAll(' ', '-'),
  name: name,
  board: board,
  status: status,
  closeDate: d('2026-11-06'),
  allotmentDate: d(allotment),
);

void main() {
  Future<void> show(
    WidgetTester tester,
    List<Ipo> ipos, {
    Size size = const Size(800, 1600),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    await pumpWith(
      tester,
      GmpVisibility.all,
      ipos: FakeIpoRepository(ipos: ipos),
    );
  }

  Finder inCard(Finder finder) =>
      find.descendant(of: find.byType(UpcomingAllotmentCard), matching: finder);

  testWidgets('each row says the day, the date and how far off it is', (
    tester,
  ) async {
    await show(tester, [
      waiting('Later Ltd', '2026-11-10', board: IpoBoard.sme),
      waiting('Next Ltd', '2026-11-09'),
      waiting('Now Ltd', '2026-11-08', status: IpoStatus.allotment),
      waiting('Past Ltd', '2026-11-07', status: IpoStatus.allotment),
    ]);

    expect(inCard(find.text('Upcoming allotment')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('allotment-expand')));
    await tester.pumpAndSettle();
    final rows = tester.widgetList<ListTile>(inCard(find.byType(ListTile)));
    expect(
      [for (final row in rows) (row.title! as Text).data],
      ['Now Ltd', 'Next Ltd', 'Later Ltd'],
    );
    for (final text in [
      'Sun, 8 Nov',
      'Today',
      'Mon, 9 Nov',
      'Tomorrow',
      'Tue, 10 Nov',
      'In 2 days',
      'SME · Closed 6 Nov',
    ]) {
      expect(inCard(find.text(text)), findsOneWidget, reason: text);
    }
  });

  testWidgets('it sits below Top subscribed', (tester) async {
    await show(tester, [openMainboard(), waiting('Next Ltd', '2026-11-09')]);
    expect(
      tester.getTopLeft(find.text('Upcoming allotment')).dy,
      greaterThan(tester.getBottomLeft(find.text('Top subscribed')).dy),
    );
  });

  testWidgets('no card while nothing is waiting for allotment', (tester) async {
    await show(tester, [openMainboard(), upcomingSme(), listedIpo()]);
    expect(find.text('Upcoming allotment'), findsNothing);
  });

  testWidgets('two rows, and an arrow that opens and closes the rest', (
    tester,
  ) async {
    await show(tester, [
      for (var i = 1; i <= 5; i++) waiting('Co $i', '2026-11-09'),
    ]);
    final arrow = find.byKey(const ValueKey('allotment-expand'));
    List<String?> names() => [
      for (final row in tester.widgetList<ListTile>(
        inCard(find.byType(ListTile)),
      ))
        (row.title! as Text).data,
    ];
    expect(names(), ['Co 1', 'Co 2']);
    expect(inCard(find.text('+3')), findsOneWidget);
    // The words start at the left edge, the arrow ends at the right one.
    final row = tester.getRect(arrow);
    final icon = inCard(find.byIcon(Icons.keyboard_arrow_down_rounded));
    expect(
      tester.getRect(inCard(find.text('See more'))).left - row.left,
      closeTo(16, 1),
    );
    expect(row.right - tester.getRect(icon).right, closeTo(16, 1));

    await tester.tap(arrow);
    await tester.pumpAndSettle();
    expect(names(), ['Co 1', 'Co 2', 'Co 3', 'Co 4', 'Co 5']);
    expect(inCard(find.text('+3')), findsNothing);
    expect(inCard(find.text('See less')), findsOneWidget);

    await tester.tap(arrow);
    await tester.pumpAndSettle();
    expect(names(), ['Co 1', 'Co 2']);
  });

  testWidgets('the rest opens without error when animations are off', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(tester, [
      for (var i = 1; i <= 5; i++) waiting('Co $i', '2026-11-09'),
    ]);
    await tester.tap(find.byKey(const ValueKey('allotment-expand')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(inCard(find.byType(ListTile)), findsNWidgets(5));
  });

  testWidgets('no arrow when two or fewer are waiting', (tester) async {
    await show(tester, [
      waiting('Co 1', '2026-11-09'),
      waiting('Co 2', '2026-11-09'),
    ]);
    expect(inCard(find.byType(ListTile)), findsNWidgets(2));
    expect(find.byKey(const ValueKey('allotment-expand')), findsNothing);
  });

  testWidgets('Open now and Upcoming are equally tall', (tester) async {
    // One caption fits a line, the other needs two.
    const long = 'Conceptia Information Technologies';
    await show(tester, [
      waiting(long, '2026-11-18', status: IpoStatus.upcoming),
    ]);
    Rect tile(String caption) => tester.getRect(
      find.ancestor(of: find.text(caption), matching: find.byType(Card)).first,
    );
    final open = tile('No issue open today');
    final upcoming = tile('Next: $long');
    expect(
      tester.getSize(find.text('No issue open today')).height,
      isNot(tester.getSize(find.text('Next: $long')).height),
    );
    expect(open.height, upcoming.height);
    expect(open.top, upcoming.top);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a row opens the IPO', (tester) async {
    await show(tester, [waiting('Next Ltd', '2026-11-09')]);
    await tester.tap(find.byKey(const ValueKey('allotment-next-ltd')));
    await tester.pumpAndSettle();
    expect(find.byType(IpoDetailPage), findsOneWidget);
  });

  testWidgets('a long name fits a 360 px phone', (tester) async {
    await show(tester, [
      waiting(
        'Krishna Buildspace Infrastructure Developers Limited',
        '2026-11-18',
      ),
    ], size: const Size(360, 1200));
    expect(inCard(find.text('In 10 days')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
