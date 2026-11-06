import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/errors/app_exception.dart';
import 'package:investor/core/errors/failure.dart';
import 'package:investor/core/result/result.dart';

void main() {
  test('guard wraps a value in Ok', () async {
    final result = await guard(() async => 42);
    expect(result.isOk, isTrue);
    expect(result.valueOrNull, 42);
  });

  test('guard maps each data-layer exception to its failure', () async {
    final cases = <AppException, Type>{
      const NetworkException('x'): NetworkFailure,
      const ServerException('x', statusCode: 503): ServerFailure,
      const ParseException('x'): ParseFailure,
      const CacheException('x'): CacheFailure,
    };
    for (final MapEntry(key: error, value: type) in cases.entries) {
      final result = await guard<int>(() async => throw error);
      expect(result, isA<Err<int>>());
      expect((result as Err<int>).failure.runtimeType, type);
    }
  });

  test('guard keeps the status code of a server failure', () async {
    final result = await guard<int>(
      () async => throw const ServerException('down', statusCode: 503),
    );
    final failure = (result as Err<int>).failure as ServerFailure;
    expect(failure.statusCode, 503);
  });

  test('guard turns anything unexpected into UnexpectedFailure', () async {
    final result = await guard<int>(() async => throw StateError('boom'));
    expect((result as Err<int>).failure, isA<UnexpectedFailure>());
  });

  test('fold reaches the right branch', () {
    const Result<int> ok = Ok(1);
    const Result<int> err = Err(NetworkFailure('x'));
    String describe(Result<int> r) =>
        r.fold(onErr: (f) => 'err', onOk: (v) => 'ok $v');
    expect(describe(ok), 'ok 1');
    expect(describe(err), 'err');
  });
}
