import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/errors/app_exception.dart';
import 'package:investor/features/app_config/data/models/app_config_mapper.dart';
import 'package:investor/features/app_config/data/models/app_config_model.dart';
import 'package:investor/features/app_config/data/models/config_json_readers.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';

AppConfig parse(Map<String, dynamic> json) =>
    AppConfigModel.parse(json).toEntity(origin: ConfigOrigin.remote);

void main() {
  group('AppConfigModel.parse', () {
    test('reads the documented sample shape', () {
      final config = parse({
        'schema_version': 1,
        'app_logo': 'https://cdn.example.com/logo.png',
        'theme': {'primary': '#0f5d7a', 'secondary': '#2e728b'},
        'banners': [
          {
            'id': 'b1',
            'image': 'https://cdn.example.com/b1.png',
            'title': 'Diwali',
            'deep_link': '/allotment',
            'priority': 1,
            'start': '2026-11-06T00:00:00+05:30',
            'end': '2026-11-11T23:59:59+05:30',
          },
        ],
        'feature_flags': {'show_offers': true, 'maintenance': false},
        'min_app_version': '1.0.0',
      });

      expect(config.logoUrl, 'https://cdn.example.com/logo.png');
      expect(config.theme.primaryArgb, 0xFF0F5D7A);
      expect(config.banners.single.deepLink, '/allotment');
      expect(config.banners.single.start, DateTime.utc(2026, 11, 5, 18, 30));
      expect(config.flag('show_offers'), isTrue);
      expect(config.maintenance.enabled, isFalse);
      expect(config.update.minVersion.toString(), '1.0.0');
    });

    test('a document without schema_version is not a config', () {
      expect(
        () => AppConfigModel.parse({'error': 'not found'}),
        throwsFormatException,
      );
    });

    test('one malformed banner is dropped, the rest survive', () {
      final config = parse({
        'schema_version': 1,
        'banners': [
          {'id': 'ok', 'image': 'https://x.com/a.png', 'title': 'Fine'},
          {
            'id': 'bad-date',
            'image': 'https://x.com/b.png',
            'title': 'B',
            'start': 'next week',
          },
          {'id': 'no-title', 'image': 'https://x.com/c.png'},
          'not an object',
          {'id': 'js', 'image': 'javascript:alert(1)', 'title': 'Nope'},
        ],
      });
      expect(config.banners.map((b) => b.id), ['ok']);
    });

    test('duplicate banner ids keep the first', () {
      final config = parse({
        'schema_version': 1,
        'banners': [
          {'id': 'a', 'image': 'https://x.com/1.png', 'title': 'First'},
          {'id': 'a', 'image': 'https://x.com/2.png', 'title': 'Copy'},
        ],
      });
      expect(config.banners.single.title, 'First');
    });

    test('priority written as a string still sorts', () {
      final model = AppConfigModel.parse({
        'schema_version': 1,
        'banners': [
          {
            'id': 'a',
            'image': 'https://x.com/1.png',
            'title': 'A',
            'priority': '3',
          },
        ],
      });
      expect(model.banners.single.priority, 3);
    });

    test('wrongly typed sections fall back to defaults', () {
      final config = parse({
        'schema_version': 1,
        'theme': 'blue',
        'feature_flags': {'maintenance': 'yes', 'show_banners': true},
        'banners': {'id': 'not a list'},
        'store_urls': ['nope'],
      });
      expect(config.theme.primaryArgb, isNull);
      // "yes" is not guessed into true: a guessed maintenance switch would
      // take the whole app down.
      expect(config.maintenance.enabled, isFalse);
      expect(config.flag('show_banners'), isTrue);
      expect(config.banners, isEmpty);
      expect(config.update.androidStoreUrl, isNull);
    });

    test('either maintenance switch turns maintenance on', () {
      expect(
        parse({
          'schema_version': 1,
          'feature_flags': {'maintenance': true},
        }).maintenance.enabled,
        isTrue,
      );
      final viaObject = parse({
        'schema_version': 1,
        'maintenance': {'enabled': true, 'message': 'Upgrading the database'},
      });
      expect(viaObject.maintenance.enabled, isTrue);
      expect(viaObject.maintenance.message, 'Upgrading the database');
    });

    test('a launcher icon this build does not ship becomes default', () {
      final config = parse({
        'schema_version': 1,
        'launcher_icon': 'holi',
        'festival_themes': [
          {'id': 'holi', 'primary': '#e11d48', 'launcher_icon': 'holi'},
          {'id': 'diwali', 'launcher_icon': 'diwali'},
        ],
      });
      expect(config.launcherIcon, 'default');
      expect(config.scheduledThemes.first.launcherIcon, isNull);
      expect(config.scheduledThemes.last.launcherIcon, 'diwali');
    });

    test('theme mode is read case-insensitively', () {
      final config = parse({
        'schema_version': 1,
        'theme': {'mode': 'Dark'},
      });
      expect(config.theme.preference, ThemePreference.dark);
    });

    test('texts keep only strings', () {
      final config = parse({
        'schema_version': 1,
        'texts': {
          'en': {'home_greeting': 'Hello', 'count': 3},
          'hi': 'not a map',
        },
      });
      expect(config.text('en', 'home_greeting'), 'Hello');
      expect(config.text('en', 'count'), isNull);
      expect(config.text('hi', 'home_greeting'), isNull);
    });
  });

  group('decodeConfigJson', () {
    test('rejects invalid JSON and non-objects with ParseException', () {
      expect(() => decodeConfigJson('{'), throwsA(isA<ParseException>()));
      expect(() => decodeConfigJson('[1,2]'), throwsA(isA<ParseException>()));
    });
  });

  test('the bundled default config parses', () {
    final raw = File('assets/config/default_config.json').readAsStringSync();
    final config = parse(jsonDecode(raw) as Map<String, dynamic>);
    expect(config.schemaVersion, 1);
    expect(config.maintenance.enabled, isFalse);
    expect(config.homeSections, isNotEmpty);
  });

  test('the published website configs parse without losing anything', () {
    for (final name in ['app-config.json', 'app-config.staging.json']) {
      final file = File('../web/public/$name');
      if (!file.existsSync()) continue;
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final config = parse(json);
      expect(
        config.banners.length,
        (json['banners'] as List<Object?>).length,
        reason: '$name: a banner was dropped as malformed',
      );
      expect(
        config.scheduledThemes.length,
        (json['festival_themes'] as List<Object?>).length,
        reason: '$name: a festival theme was dropped as malformed',
      );
    }
  });
}
