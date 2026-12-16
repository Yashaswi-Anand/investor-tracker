import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_application_charts.dart';
import 'package:investor/features/ipo/presentation/widgets/ipo_application_sections.dart';
import 'package:investor/l10n/gen/app_localizations.dart';

/// Atomberg's book as NSE gave it on 15 Dec 2026.
const atomberg = Ipo(
  slug: 'atomberg-technologies-limited',
  name: 'Atomberg Technologies Limited',
  status: IpoStatus.open,
  priceBandHigh: 127,
  lotSize: 118,
  subscriptionRetail: 58.44,
  registrar: 'KFin Technologies Limited',
  details: IpoDetails(
    documents: [IpoDocument(IpoDocumentKind.rhp)],
    registrarContact: 'Desk , +91 40 0000 0000 , ipo@example.com',
    categoryBook: CategoryBook(
      at: '15-Dec-2026 13:18:00 IST',
      allExchanges: true,
      rows: [
        CategoryRow(key: 'qib', bid: 117683642, times: 3.76),
        CategoryRow(key: 'nii', bid: 1594691058, times: 101.87),
        CategoryRow(key: 'nii_big', bid: 1154957922, times: 110.67),
        CategoryRow(key: 'nii_small', bid: 439733136, times: 84.27),
        CategoryRow(key: 'retail', bid: 609862114, times: 58.44),
        CategoryRow(key: 'employee', bid: 5625414, times: 16.59),
      ],
    ),
  ),
);

Future<void> pumpSections(WidgetTester tester, Ipo ipo) async {
  tester.view.physicalSize = const Size(1080, 4200);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: RepaintBoundary(
            key: const ValueKey('sections'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ApplicationSizesCard(ipo: ipo),
                AllotmentChanceCard(ipo: ipo),
                CategoryBookTable(ipo: ipo),
                OfferDocumentsCard(ipo: ipo),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the sections draw gauges, a scale, a donut and bars', (
    tester,
  ) async {
    await pumpSections(tester, atomberg);

    expect(find.byType(LotZoneScale), findsOneWidget);
    expect(find.text('Application sizes'), findsOneWidget);

    expect(find.byType(ChanceGauge), findsNWidgets(2));
    expect(find.text('1 : 58'), findsOneWidget); // retail
    expect(find.text('1 : 84'), findsOneWidget); // sHNI
    expect(find.text('Very low'), findsNWidgets(2));

    expect(find.byType(DemandDonut), findsOneWidget);
    expect(find.text('Where the money is'), findsOneWidget);
    // Demand, then applications: estimated, so marked ≤, QIBs left out.
    expect(find.byType(DemandBars), findsNWidgets(2));
    expect(find.text('Applications'), findsOneWidget);
    expect(find.text('≤ 51,68,323'), findsOneWidget); // retail, 1 lot each
    expect(find.textContaining('the most there could be'), findsOneWidget);
    expect(find.text('₹1,495 Cr'), findsOneWidget); // QIB demand
    expect(find.text('₹7,745 Cr'), findsOneWidget); // retail demand

    expect(find.text('Red Herring Prospectus'), findsOneWidget);
    expect(find.text('Registrar contact'), findsOneWidget);
  });

  testWidgets('an SME issue with no reservation shows sizes but no odds', (
    tester,
  ) async {
    await pumpSections(
      tester,
      const Ipo(
        slug: 'dasra',
        name: 'Dasra',
        board: IpoBoard.sme,
        status: IpoStatus.open,
        priceBandHigh: 194,
        lotSize: 600,
        details: IpoDetails(
          categoryBook: CategoryBook(
            rows: [
              CategoryRow(key: 'nii', bid: 795000, applications: 73),
              CategoryRow(key: 'retail', bid: 109200, applications: 91),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(LotZoneScale), findsOneWidget);
    expect(find.text('Individual (min)'), findsOneWidget);
    expect(find.byType(ChanceGauge), findsNothing);
    // NSE's own application counts: shown as they are, no ≤ and no note.
    expect(find.byType(DemandBars), findsNWidgets(2));
    expect(find.text('73'), findsOneWidget);
    expect(find.textContaining('≤'), findsNothing);
    expect(find.text('As reported by NSE'), findsNWidgets(2));
  });
}
