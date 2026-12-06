import 'package:auto_size_text_next/auto_size_text_next.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

void main() {
  testWidgets(
    'pumping and resizing AutoSizeText 50 times leaks no TextPainter',
    experimentalLeakTesting: LeakTesting.settings.withTrackedAll(),
    (WidgetTester tester) async {
      for (int i = 0; i < 50; i++) {
        final double width = 80.0 + (i % 10) * 20.0;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: width,
                height: 60,
                child: const AutoSizeText(
                  'Leak check for TextPainter disposal across many resizes',
                  style: TextStyle(fontSize: 28),
                  minFontSize: 6,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
