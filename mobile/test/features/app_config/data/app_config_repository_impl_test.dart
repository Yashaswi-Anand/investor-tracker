import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/errors/app_exception.dart';
import 'package:investor/core/errors/failure.dart';
import 'package:investor/core/result/result.dart';
import 'package:investor/features/app_config/data/datasources/bundled_config_data_source.dart';
import 'package:investor/features/app_config/data/datasources/config_local_data_source.dart';
import 'package:investor/features/app_config/data/datasources/config_remote_data_source.dart';
import 'package:investor/features/app_config/data/repositories/app_config_repository_impl.dart';
import 'package:investor/features/app_config/domain/entities/app_config.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements ConfigRemoteDataSource {}

class MockLocal extends Mock implements ConfigLocalDataSource {}

class MockBundled extends Mock implements BundledConfigDataSource {}

void main() {
  late MockRemote remote;
  late MockLocal local;
  late MockBundled bundled;
  late AppConfigRepositoryImpl repository;
  final now = DateTime.utc(2026, 11, 6, 10);

  Map<String, dynamic> doc({String logo = 'https://x.com/logo.png'}) => {
    'schema_version': 1,
    'app_logo': logo,
  };

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(DateTime(2000));
  });

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    bundled = MockBundled();
    repository = AppConfigRepositoryImpl(
      remote: remote,
      local: local,
      bundled: bundled,
      clock: () => now,
    );
    when(() => local.write(any(), any())).thenAnswer((_) async {});
  });

  group('loadLastKnown', () {
    test('prefers the cached server copy', () async {
      when(() => local.read()).thenReturn((
        json: doc(logo: 'https://x.com/cached.png'),
        fetchedAt: now,
      ));
      final config = await repository.loadLastKnown();
      expect(config.origin, ConfigOrigin.cache);
      expect(config.logoUrl, 'https://x.com/cached.png');
      verifyNever(() => bundled.read());
      verifyZeroInteractions(remote);
    });

    test('falls back to the bundled copy with no cache', () async {
      when(() => local.read()).thenReturn(null);
      when(() => bundled.read()).thenAnswer((_) async => doc());
      final config = await repository.loadLastKnown();
      expect(config.origin, ConfigOrigin.bundled);
    });

    test('skips a cache that is no longer a valid config', () async {
      when(
        () => local.read(),
      ).thenReturn((json: <String, dynamic>{'oops': true}, fetchedAt: now));
      when(() => bundled.read()).thenAnswer((_) async => doc());
      final config = await repository.loadLastKnown();
      expect(config.origin, ConfigOrigin.bundled);
    });

    test('opens on defaults even if the bundled asset is broken', () async {
      when(() => local.read()).thenReturn(null);
      when(() => bundled.read()).thenThrow(const ParseException('broken'));
      expect(await repository.loadLastKnown(), same(AppConfig.fallback));
    });
  });

  group('refresh', () {
    test('returns the server copy and caches it', () async {
      final json = doc(logo: 'https://x.com/new.png');
      when(() => remote.fetch()).thenAnswer((_) async => json);

      final result = await repository.refresh();

      final config = (result as Ok<AppConfig>).value;
      expect(config.origin, ConfigOrigin.remote);
      expect(config.logoUrl, 'https://x.com/new.png');
      expect(config.fetchedAt, now);
      verify(() => local.write(json, now)).called(1);
    });

    test('a network failure is a failure and touches no cache', () async {
      when(() => remote.fetch()).thenThrow(const NetworkException('offline'));
      final result = await repository.refresh();
      expect((result as Err<AppConfig>).failure, isA<NetworkFailure>());
      verifyNever(() => local.write(any(), any()));
    });

    test('a server document that is not a config is never cached', () async {
      when(
        () => remote.fetch(),
      ).thenAnswer((_) async => {'message': 'Not Found'});
      final result = await repository.refresh();
      expect((result as Err<AppConfig>).failure, isA<ParseFailure>());
      verifyNever(() => local.write(any(), any()));
    });

    test('a cache write failure does not fail the refresh', () async {
      when(() => remote.fetch()).thenAnswer((_) async => doc());
      when(
        () => local.write(any(), any()),
      ).thenThrow(const CacheException('disk full'));
      final result = await repository.refresh();
      expect(result.isOk, isTrue);
    });
  });
}
