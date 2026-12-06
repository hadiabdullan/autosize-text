import 'package:auto_size_text_next/auto_size_text_next.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('inside horizontal Row without Expanded renders at max size',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(),
          child: Row(
            children: <Widget>[
              AutoSizeText(
                'Unbounded Row Text',
                style: TextStyle(fontSize: 28),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.style!.fontSize, 28);
  });

  testWidgets('inside ListView uses width and maxLines',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: SizedBox(
            width: 160,
            height: 300,
            child: ListView(
              children: const <Widget>[
                AutoSizeText(
                  'Very long text inside a ListView constrained by maxLines',
                  style: TextStyle(fontSize: 30),
                  minFontSize: 8,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.style!.fontSize, lessThan(30));
  });

  testWidgets('SizedBox(width: 0) does not throw and produces finite fontSize',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(),
          child: Center(
            child: SizedBox(
              width: 0,
              height: 50,
              child: AutoSizeText(
                'Zero Width',
                style: TextStyle(fontSize: 24),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.style!.fontSize!.isFinite, isTrue);
  });
}
