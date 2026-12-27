import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/errors/error_reporter.dart';

void main() {
  test('personal data is masked before it is sent', () {
    final out = ErrorReporter.scrub(
      'PAN ABCDE1234F for user@example.com, 9876543210, '
      'https://x.test/?key=SECRET123&slug=a Bearer abc.def',
    );
    expect(out, isNot(contains('ABCDE1234F')));
    expect(out, contains('[PAN]'));
    expect(out, isNot(contains('user@example.com')));
    expect(out, isNot(contains('9876543210')));
    expect(out, isNot(contains('SECRET123')));
    expect(out, contains('key=[hidden]'));
    expect(out, contains('Bearer [hidden]'));
    expect(out, contains('slug=a'));
  });
}
