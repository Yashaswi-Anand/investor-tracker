import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/theme/app_theme.dart';
import 'package:investor/core/utils/calendar_date.dart';
import 'package:investor/core/utils/formatters.dart';
import 'package:investor/features/app_config/domain/entities/theme_spec.dart';
import 'package:investor/features/app_config/presentation/widgets/banner_carousel.dart';
import 'package:investor/features/ipo/domain/entities/ipo.dart';
import 'package:investor/features/ipo/presentation/widgets/hot_ipo_slide.dart';
import 'package:investor/l10n/gen/app_localizations.dart';

const _ipos = [
  Ipo(
    slug: 'a',
    name: 'Alpha Tech Limited',
    status: IpoStatus.open,
    subscriptionTotal: 112.55,
    lotSize: 100,
    priceBandHigh: 148,
  ),
  Ipo(
    slug: 'b',
    name: 'A Company With A Very Long Name Limited',
    status: IpoStatus.upcoming,
    lotSize: 1200,
    priceBandHigh: 120,
  ),
];

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits every phone width in ${locale.languageCode}', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      for (final width in [320.0, 360.0, 412.0]) {
        tester.view.physicalSize = Size(width, 700);
        for (final ipo in _ipos) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              theme: AppTheme.light(const ThemeSpec(), remoteFonts: false),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: BannerCarousel(
                  banners: const [],
                  autoAdvance: null,
                  slides: [
                    CarouselSlide(
                      id: ipo.slug,
                      title: ipo.name,
                      child: HotIpoCard(
                        ipo: ipo,
                        hideGmp: true,
                        countdown: 'Closes in 2 days',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$width ${ipo.slug}');
          // The investment stays at the slide's right edge, inside its
          // 16 px of padding.
          final slide = tester.getRect(find.byType(HotIpoCard));
          final amount = tester.getRect(find.text(Fmt.inr(ipo.minInvestment)));
          expect(amount.right, closeTo(slide.right - 16, 1));
        }
      }
    });
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('a listed slide fits in ${locale.languageCode}', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      for (final width in [320.0, 360.0, 412.0]) {
        tester.view.physicalSize = Size(width, 700);
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            theme: AppTheme.light(const ThemeSpec(), remoteFonts: false),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => BannerCarousel(
                  banners: const [],
                  autoAdvance: null,
                  slides: [
                    listedIpoSlide(
                      context,
                      Ipo(
                        slug: 'c',
                        name: 'A Company With A Very Long Name Limited',
                        status: IpoStatus.listed,
                        priceBandHigh: 12345.5,
                        listingDate: CalendarDate.tryParse('2026-12-24'),
                        listingPrice: 10000.25,
                        listingGainPct: -19,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: '$width');
        expect(find.text('₹10,000.25'), findsOneWidget);
        expect(find.text('−19.0%'), findsOneWidget);
      }
    });
  }
}
