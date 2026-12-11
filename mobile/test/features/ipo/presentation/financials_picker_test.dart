import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_charts.dart';
import 'package:investor/l10n/gen/app_localizations.dart';

const _financials = Financials(
  periods: ['31 Mar 2026', '31 Mar 2025', '31 Mar 2024'],
  rows: {
    'revenue': [300, 200, 100],
    'profit': [30, 20, -10],
    'ebitda': [40, 25, 5],
    'net_worth': [500, 400, 300],
    'assets': [900, 800, 700],
    'borrowing': [50, 60, 70],
  },
);

Future<void> _pump(WidgetTester tester, double width) async {
  tester.view.physicalSize = const Size(1600, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: const FinancialsView(financials: _financials),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('arrows show where the metric track has more, and slide it', (
    tester,
  ) async {
    await _pump(tester, 320);
    // At the start: more to the right only.
    expect(find.byTooltip('Next page'), findsOneWidget);
    expect(find.byTooltip('Previous page'), findsNothing);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Previous page'), findsOneWidget);

    // Far enough right, the right arrow folds away.
    for (
      var i = 0;
      i < 5 && find.byTooltip('Next page').evaluate().isNotEmpty;
      i++
    ) {
      await tester.tap(find.byTooltip('Next page'));
      await tester.pumpAndSettle();
    }
    expect(find.byTooltip('Next page'), findsNothing);
    expect(find.byTooltip('Previous page'), findsOneWidget);
  });

  testWidgets('no arrows when every metric fits', (tester) async {
    await _pump(tester, 1400);
    expect(find.byTooltip('Next page'), findsNothing);
    expect(find.byTooltip('Previous page'), findsNothing);
  });

  testWidgets('a metric pill switches the chart', (tester) async {
    await _pump(tester, 1400);
    expect(find.text('300'), findsOneWidget);
    await tester.tap(find.text('Profit'));
    await tester.pumpAndSettle();
    expect(find.text('-10'), findsOneWidget);
  });
}
