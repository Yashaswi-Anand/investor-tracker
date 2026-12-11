import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/app_config/domain/entities/gmp_visibility.dart';

void main() {
  group('GmpVisibility.fromJson', () {
    test('reads the four page switches', () {
      expect(
        GmpVisibility.fromJson(const {
          'hideGmpHome': true,
          'hideGmpCarousel': false,
          'hideGmpIpoList': true,
          'hideGmpIpoDetail': false,
        }),
        const GmpVisibility(home: true, ipoList: true),
      );
    });

    test('the old single switch fills every missing page', () {
      expect(
        GmpVisibility.fromJson(const {'hideGmp': true}),
        GmpVisibility.all,
      );
      expect(
        GmpVisibility.fromJson(const {'hideGmp': false}),
        GmpVisibility.none,
      );
    });

    test('a page switch that is present wins over the old one', () {
      expect(
        GmpVisibility.fromJson(const {
          'hideGmp': true,
          'hideGmpCarousel': false,
        }),
        const GmpVisibility(home: true, ipoList: true, ipoDetail: true),
      );
      expect(
        GmpVisibility.fromJson(const {
          'hideGmp': false,
          'hideGmpIpoDetail': true,
        }),
        const GmpVisibility(ipoDetail: true),
      );
    });

    test('nothing, or nothing usable, shows GMP everywhere', () {
      expect(GmpVisibility.fromJson(null), GmpVisibility.none);
      expect(GmpVisibility.fromJson(const {}), GmpVisibility.none);
      expect(
        GmpVisibility.fromJson(const {'hideGmp': 'yes', 'hideGmpHome': 1}),
        GmpVisibility.none,
      );
    });

    test('round-trips through toJson, as the device copy is saved', () {
      const visibility = GmpVisibility(carousel: true, ipoDetail: true);
      expect(GmpVisibility.fromJson(visibility.toJson()), visibility);
    });
  });
}
