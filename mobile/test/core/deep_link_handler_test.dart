import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/router/deep_link_handler.dart';
import 'package:investor/core/router/route_paths.dart';

void main() {
  const site = 'https://investor.socialriser.com';

  LinkTarget? resolve(String? link) => DeepLinkHandler.resolve(link);

  test('an app path with a screen opens in the app, query kept', () {
    final target = resolve('/?tab=sme');
    expect(target, isA<InAppTarget>());
    expect((target! as InAppTarget).location, '/?tab=sme');
  });

  test('the website URL of a native screen opens in the app', () {
    expect(resolve('$site/onboarding'), isA<InAppTarget>());
  });

  test('a path with no screen yet opens on the website', () {
    final target = resolve('/about?tab=1');
    expect(target, isA<WebsiteTarget>());
    expect((target! as WebsiteTarget).uri.toString(), '$site/about?tab=1');
  });

  test('allotment links land on the IPO list while the check is off', () {
    final target = resolve('/allotment?pan=1');
    expect(target, isA<InAppTarget>());
    expect((target! as InAppTarget).location, '/ipo');
    expect(resolve('$site/allotment'), isA<InAppTarget>());
  });

  test('another site opens in the browser', () {
    final target = resolve('https://www.nseindia.com/');
    expect(target, isA<ExternalTarget>());
  });

  test('unsafe or empty links are refused', () {
    for (final link in [
      null,
      '',
      '  ',
      'javascript:alert(1)',
      'intent://x#Intent;end',
      'file:///sdcard/x',
      'allotment',
    ]) {
      expect(resolve(link), isNull, reason: '$link');
    }
  });

  test('an IPO page on the website opens in the app', () {
    final target = resolve('$site/ipo/vedant-poly-fabs-limited');
    expect((target! as InAppTarget).location, '/ipo/vedant-poly-fabs-limited');
  });

  test('RoutePaths knows its screens, with or without a trailing slash', () {
    expect(RoutePaths.isNative('/onboarding/'), isTrue);
    expect(RoutePaths.isNative('/ipo'), isTrue);
    expect(RoutePaths.isNative('/ipo/abc'), isTrue);
    expect(RoutePaths.isNative('/ipo/abc/rhp'), isFalse);
    expect(RoutePaths.isNative('/allotment'), isFalse);
  });
}
