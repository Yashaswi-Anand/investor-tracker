import 'package:flutter_test/flutter_test.dart';
import 'package:investor/features/news/domain/highlight.dart';

List<String> keys(String text) => [
  for (final p in splitHighlights(text))
    if (p.key) p.text,
];

void main() {
  test('highlights figures and dates from the paragraph itself', () {
    expect(
      keys('A Rs 3,700 crore issue opens on December 17, closes 19 December.'),
      ['Rs 3,700 crore', 'December 17', '19 December'],
    );
    expect(keys('Price band Rs 104 to Rs 110; GMP ₹38.'), [
      'Rs 104 to Rs 110',
      '₹38',
    ]);
    expect(keys('Subscribed 12.5 times, retail 3.2x, 20% for staff.'), [
      '12.5 times',
      '3.2x',
      '20%',
    ]);
  });

  test('leaves plain text alone and loses nothing', () {
    const text = 'Plans 200 new branches, led by its founder.';
    expect(keys(text), isEmpty);
    const mixed = 'It raises Rs 50 crore on Dec 2.';
    expect(splitHighlights(mixed).map((p) => p.text).join(), mixed);
  });
}
