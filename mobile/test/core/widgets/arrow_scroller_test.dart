import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:investor/core/widgets/arrow_scroller.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets('the arrow moves the row, reduced motion: $reduced', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: const Scaffold(
              body: ArrowScroller(child: SizedBox(width: 3000, height: 40)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final row = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(row.position.pixels, 0);

      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final moved = row.position.pixels;
      expect(moved, greaterThan(100));

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(row.position.pixels, lessThan(moved));
    });
  }
}
