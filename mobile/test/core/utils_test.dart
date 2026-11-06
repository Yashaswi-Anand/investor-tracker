import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/utils/app_version.dart';
import 'package:investor/core/utils/hex_color.dart';
import 'package:investor/core/utils/time_window.dart';
import 'package:investor/core/utils/url_utils.dart';

void main() {
  group('AppVersion', () {
    test('compares numerically, not as text', () {
      expect(
        AppVersion.tryParse('1.10.0')! > AppVersion.tryParse('1.9.0')!,
        isTrue,
      );
    });

    test('treats missing parts as zero', () {
      expect(AppVersion.tryParse('1.2'), AppVersion.tryParse('1.2.0'));
      expect(
        AppVersion.tryParse('1.2').hashCode,
        AppVersion.tryParse('1.2.0').hashCode,
      );
    });

    test('ignores build and pre-release suffixes', () {
      expect(AppVersion.tryParse('1.4.0+17'), AppVersion.tryParse('1.4.0'));
      expect(AppVersion.tryParse('2.0.0-beta'), AppVersion.tryParse('2.0.0'));
    });

    test('rejects what is not a version', () {
      for (final raw in [null, '', 'latest', '1.x', '1..2', '-1.0']) {
        expect(AppVersion.tryParse(raw), isNull, reason: '$raw');
      }
    });
  });

  group('parseHexArgb', () {
    test('reads #RGB, #RRGGBB and #AARRGGBB', () {
      expect(parseHexArgb('#0f5d7a'), 0xFF0F5D7A);
      expect(parseHexArgb('fff'), 0xFFFFFFFF);
      expect(parseHexArgb('#800F5D7A'), 0x800F5D7A);
    });

    test('returns null for a typo instead of a colour', () {
      for (final raw in [null, '', '#12', 'teal', '#0f5d7g', '#12345']) {
        expect(parseHexArgb(raw), isNull, reason: '$raw');
      }
    });
  });

  group('isWithinWindow', () {
    final now = DateTime.utc(2026, 11, 8, 12);

    test('open bounds always match', () {
      expect(isWithinWindow(now), isTrue);
    });

    test('bounds are inclusive', () {
      expect(isWithinWindow(now, start: now, end: now), isTrue);
    });

    test('before the start or after the end does not match', () {
      expect(
        isWithinWindow(now, start: now.add(const Duration(seconds: 1))),
        isFalse,
      );
      expect(
        isWithinWindow(now, end: now.subtract(const Duration(seconds: 1))),
        isFalse,
      );
    });

    test('compares instants across time zones', () {
      // 17:30 IST is 12:00 UTC.
      final start = DateTime.parse('2026-11-08T17:30:00+05:30');
      expect(isWithinWindow(now, start: start), isTrue);
    });
  });

  group('isWebUrl', () {
    test('accepts http and https with a host', () {
      expect(isWebUrl('https://investor.socialriser.com/a.png'), isTrue);
      expect(isWebUrl('http://example.com'), isTrue);
    });

    test('rejects everything else', () {
      for (final raw in [
        null,
        '',
        '/relative.png',
        'javascript:alert(1)',
        'file:///etc/passwd',
        'https://',
      ]) {
        expect(isWebUrl(raw), isFalse, reason: '$raw');
      }
    });
  });
}
