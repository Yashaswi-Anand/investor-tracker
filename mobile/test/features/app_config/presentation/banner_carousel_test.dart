import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/providers/core_providers.dart';
import 'package:investor/core/theme/app_theme.dart';
import 'package:investor/features/app_config/domain/entities/app_banner.dart';
import 'package:investor/features/app_config/domain/entities/theme_spec.dart';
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
  ThemeData? theme,
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [networkImagesEnabledProvider.overrideWithValue(false)],
    child: MaterialApp(
      theme: theme,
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

  // The page behind the dots, as measured on a phone in the light theme.
  for (final (name, theme, page) in [
    (
      'light',
      AppTheme.light(const ThemeSpec(), remoteFonts: false),
      0xFFC4D6DD,
    ),
    ('dark', AppTheme.dark(const ThemeSpec(), remoteFonts: false), 0xFF0B0F12),
  ]) {
    testWidgets('every dot stands out from the $name page', (tester) async {
      await pumpCarousel(tester, theme: theme);
      final dots = [
        for (final dot in tester.widgetList<AnimatedContainer>(
          find.byType(AnimatedContainer),
        ))
          (dot.decoration! as BoxDecoration).color!,
      ];
      expect(dots, hasLength(banners.length));
      final behind = Color(page);
      for (final dot in dots) {
        final a = Color.alphaBlend(dot, behind).computeLuminance() + 0.05;
        final b = behind.computeLuminance() + 0.05;
        expect(a > b ? a / b : b / a, greaterThan(1.8));
      }
    });
  }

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

  testWidgets('a swipe pauses auto-advance, which then resumes', (
    tester,
  ) async {
    await pumpCarousel(tester, autoAdvance: const Duration(seconds: 5));
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Happy Diwali'), findsOneWidget);
    // Paused: an advance would be due, but the reader is looking.
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text('Happy Diwali'), findsOneWidget);
    // Resumed after ten idle seconds, then one interval: back to the first.
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Check allotment'), findsOneWidget);
  });

  testWidgets('app slides follow the banners and are announced', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var tapped = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [networkImagesEnabledProvider.overrideWithValue(false)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BannerCarousel(
              banners: const [],
              autoAdvance: null,
              slides: [
                CarouselSlide(
                  id: 'x',
                  title: 'Beta Foods',
                  onTap: () => tapped = true,
                  child: const ColoredBox(color: Colors.teal),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Beta Foods. Banner 1 of 1.'), findsOneWidget);
    await tester.tap(find.byType(ColoredBox).last);
    expect(tapped, isTrue);
    handle.dispose();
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
