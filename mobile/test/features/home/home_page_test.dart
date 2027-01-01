import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/errors/failure.dart';
import 'package:investor/core/result/result.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:investor/features/app_config/presentation/widgets/banner_carousel.dart';
import 'package:investor/features/home/presentation/widgets/quick_links.dart';
import 'package:investor/features/onboarding/presentation/pages/onboarding_page.dart';

import '../../helpers/ipo_fixtures.dart';
import '../../helpers/test_app.dart';

final now = DateTime.utc(2026, 11, 8, 6);

AppConfig homeConfig({
  List<HomeSection>? sections,
  Map<String, bool> flags = const {},
}) => AppConfig(
  featureFlags: flags,
  homeSections:
      sections ??
      const [HomeSection(id: 'banners'), HomeSection(id: 'quick_links')],
  banners: [
    AppBanner(
      id: 'diwali',
      imageUrl: 'https://x.com/d.png',
      title: 'Happy Diwali',
      start: now.subtract(const Duration(days: 1)),
      end: now.add(const Duration(days: 1)),
    ),
    AppBanner(
      id: 'over',
      imageUrl: 'https://x.com/o.png',
      title: 'Expired offer',
      end: now.subtract(const Duration(days: 1)),
    ),
  ],
);

void main() {
  testWidgets('draws sections in the server order, only active banners', (
    tester,
  ) async {
    await pumpInvestorApp(tester, config: homeConfig(), now: now);
    expect(find.text('Happy Diwali'), findsOneWidget);
    expect(find.text('Expired offer'), findsNothing);
    expect(find.byType(QuickLinks), findsOneWidget);

    final bannerY = tester.getTopLeft(find.byType(BannerCarousel)).dy;
    final linksY = tester.getTopLeft(find.byType(QuickLinks)).dy;
    expect(bannerY, lessThan(linksY));
  });

  testWidgets('reorders when the server reorders', (tester) async {
    await pumpInvestorApp(
      tester,
      now: now,
      config: homeConfig(
        sections: const [
          HomeSection(id: 'quick_links'),
          HomeSection(id: 'banners'),
        ],
      ),
    );
    final bannerY = tester.getTopLeft(find.byType(BannerCarousel)).dy;
    final linksY = tester.getTopLeft(find.byType(QuickLinks)).dy;
    expect(linksY, lessThan(bannerY));
  });

  testWidgets('a flag switched off hides its section', (tester) async {
    await pumpInvestorApp(
      tester,
      now: now,
      config: homeConfig(
        flags: {'show_banners': false},
        sections: const [
          HomeSection(id: 'banners', flag: 'show_banners'),
          HomeSection(id: 'quick_links'),
        ],
      ),
    );
    expect(find.byType(BannerCarousel), findsNothing);
    expect(find.byType(QuickLinks), findsOneWidget);
  });

  testWidgets('server text overrides the bundled wording', (tester) async {
    await pumpInvestorApp(
      tester,
      now: now,
      config: const AppConfig(
        texts: {
          'en': {'app_name': 'Diwali Investor'},
        },
      ),
    );
    expect(find.text('Diwali Investor'), findsOneWidget);
    // The page heading is gone; the summary speaks for itself.
    expect(find.text('IPOs today'), findsNothing);
  });

  testWidgets('Hindi readers get the Hindi bundle', (tester) async {
    await pumpInvestorApp(
      tester,
      now: now,
      locale: const Locale('hi'),
      config: const AppConfig(),
    );
    expect(find.text('अभी खुले'), findsOneWidget);
  });

  testWidgets('says when it is showing saved content', (tester) async {
    await pumpInvestorApp(
      tester,
      now: now,
      config: const AppConfig(),
      ipoRepository: FakeIpoRepository(
        ipos: [openMainboard()],
        fromCache: true,
      ),
    );
    expect(
      find.text('Showing saved content. Pull down to refresh.'),
      findsOneWidget,
    );
  });

  testWidgets('no such line over fresh IPOs when only the config failed', (
    tester,
  ) async {
    await pumpInvestorApp(
      tester,
      now: now,
      config: const AppConfig(origin: ConfigOrigin.cache),
      refreshResult: const Err(NetworkFailure('offline')),
      ipoRepository: FakeIpoRepository(ipos: [openMainboard()]),
    );
    expect(
      find.text('Showing saved content. Pull down to refresh.'),
      findsNothing,
    );
  });

  testWidgets('a successful refresh clears the saved-content notice', (
    tester,
  ) async {
    await pumpInvestorApp(
      tester,
      now: now,
      config: const AppConfig(origin: ConfigOrigin.cache),
      refreshResult: const Ok(AppConfig(origin: ConfigOrigin.remote)),
    );
    expect(
      find.text('Showing saved content. Pull down to refresh.'),
      findsNothing,
    );
  });

  testWidgets('onboarding steps through its pages to Get started', (
    tester,
  ) async {
    await pumpInvestorApp(
      tester,
      now: now,
      onboardingSeen: false,
      config: const AppConfig(),
    );
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Live subscription'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    // Allotment is not built yet, so it is not introduced.
    expect(find.text('Allotment in one tap'), findsNothing);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(QuickLinks), findsOneWidget);
  });

  testWidgets('first launch starts with onboarding, then home', (tester) async {
    await pumpInvestorApp(
      tester,
      now: now,
      onboardingSeen: false,
      config: const AppConfig(),
    );
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('Every IPO, one place'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(QuickLinks), findsOneWidget);
  });
}
