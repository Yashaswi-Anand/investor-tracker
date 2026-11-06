import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/providers/core_providers.dart';
import 'package:investor/features/app_config/domain/entities/app_banner.dart';
import 'package:investor/features/app_config/presentation/widgets/banner_carousel.dart';
import 'package:investor/l10n/gen/app_localizations.dart';

const banners = [
  AppBanner(
    id: 'a',
    imageUrl: 'https://x.com/a.png',
    title: 'Check allotment',
    deepLink: '/allotment',
  ),
  AppBanner(
    id: 'b',
    imageUrl: 'https://x.com/b.png',
    title: 'Happy Diwali',
    subtitle: 'Festive IPOs',
  ),
];

Future<void> pumpCarousel(
  WidgetTester tester, {
  List<AppBanner> items = banners,
  Duration? autoAdvance,
  void Function(AppBanner)? onOpen,
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [networkImagesEnabledProvider.overrideWithValue(false)],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BannerCarousel(
          banners: items,
          autoAdvance: autoAdvance,
          onOpen: onOpen,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('draws the first banner with its title', (tester) async {
    await pumpCarousel(tester);
    expect(find.text('Check allotment'), findsOneWidget);
  });

  testWidgets('tapping a banner with a link opens it', (tester) async {
    AppBanner? opened;
    await pumpCarousel(tester, onOpen: (banner) => opened = banner);
    await tester.tap(find.text('Check allotment'));
    expect(opened?.id, 'a');
  });

  testWidgets('auto-advances to the next banner', (tester) async {
    await pumpCarousel(tester, autoAdvance: const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Happy Diwali'), findsOneWidget);
    expect(find.text('Festive IPOs'), findsOneWidget);
  });

  testWidgets('stops auto-advancing once the reader swipes', (tester) async {
    await pumpCarousel(tester, autoAdvance: const Duration(seconds: 5));
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Happy Diwali'), findsOneWidget);
    // Long enough for two more advances, which must not happen.
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(find.text('Happy Diwali'), findsOneWidget);
  });

  testWidgets('announces position to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCarousel(tester);
    expect(
      find.bySemanticsLabel('Check allotment. Banner 1 of 2.'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('draws nothing without banners', (tester) async {
    await pumpCarousel(tester, items: const []);
    expect(find.byType(PageView), findsNothing);
  });
}
