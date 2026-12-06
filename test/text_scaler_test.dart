import 'package:auto_size_text_next/auto_size_text_next.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _NonlinearTextScaler extends TextScaler {
  const _NonlinearTextScaler();

  @override
  double scale(double fontSize) {
    // Non-linear boost: scales small text more aggressively than large text.
    return fontSize * 1.5 + 4;
  }

  @override
  double get textScaleFactor => 1.5;

  @override
  bool operator ==(Object other) => other is _NonlinearTextScaler;

  @override
  int get hashCode => runtimeType.hashCode;
}

void main() {
  testWidgets('MediaQuery TextScaler.linear(2) halves unscaled fontSize',
      (WidgetTester tester) async {
    Future<double> pumpWithScaler(TextScaler scaler) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(textScaler: scaler),
            child: const Center(
              child: SizedBox(
                width: 200,
                height: 100,
                child: AutoSizeText(
                  'Scale Test String',
                  style: TextStyle(fontSize: 40),
                  minFontSize: 4,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ),
      );
      final Text text = tester.widget<Text>(find.byType(Text));
      return text.style!.fontSize!;
    }

    final double size1x = await pumpWithScaler(TextScaler.noScaling);
    final double size2x = await pumpWithScaler(const TextScaler.linear(2));

    final Text rendered2x = tester.widget<Text>(find.byType(Text));
    expect(rendered2x.textScaler, const TextScaler.linear(2));
    expect(size2x, closeTo(size1x / 2, 1.5));
  });

  testWidgets('explicit textScaler overrides MediaQuery',
      (WidgetTester tester) async {
    const TextScaler explicitScaler = TextScaler.linear(2.5);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.0)),
          child: Center(
            child: SizedBox(
              width: 200,
              height: 100,
              child: AutoSizeText(
                'Override',
                style: TextStyle(fontSize: 30),
                textScaler: explicitScaler,
                maxLines: 1,
              ),
            ),
          ),
        ),
      ),
    );

    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.textScaler, explicitScaler);
  });

  testWidgets('deprecated textScaleFactor behaves like TextScaler.linear',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(),
          child: Center(
            child: SizedBox(
              width: 200,
              height: 100,
              child: AutoSizeText(
                'Legacy Scale Factor',
                style: TextStyle(fontSize: 40),
                minFontSize: 4,
                // ignore: deprecated_member_use
                textScaleFactor: 2,
                maxLines: 1,
              ),
            ),
          ),
        ),
      ),
    );

    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.textScaler, const TextScaler.linear(2));
  });

  testWidgets('custom nonlinear TextScaler subclass is respected',
      (WidgetTester tester) async {
    const _NonlinearTextScaler nonlinear = _NonlinearTextScaler();
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(),
          child: Center(
            child: SizedBox(
              width: 180,
              height: 80,
              child: AutoSizeText(
                'Nonlinear Scaling',
                style: TextStyle(fontSize: 30),
                minFontSize: 4,
                textScaler: nonlinear,
                maxLines: 1,
              ),
            ),
          ),
        ),
      ),
    );

    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.textScaler, nonlinear);
    expect(text.style!.fontSize, lessThan(30));
    expect(tester.takeException(), isNull);
  });
}
