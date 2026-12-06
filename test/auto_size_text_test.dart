import 'package:auto_size_text_next/auto_size_text_next.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {double width = 200, double height = 100}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          height: height,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders Text with computed fontSize',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const AutoSizeText(
          'Short',
          style: TextStyle(fontSize: 32),
        ),
      ),
    );

    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.style!.fontSize, 32);
  });

  testWidgets('shrinks when width shrinks and grows back when width increases',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const AutoSizeText(
          'Resizable text sample',
          style: TextStyle(fontSize: 30),
          minFontSize: 6,
          maxLines: 1,
        ),
        width: 300,
      ),
    );
    final double wideSize =
        tester.widget<Text>(find.byType(Text)).style!.fontSize!;

    await tester.pumpWidget(
      _wrap(
        const AutoSizeText(
          'Resizable text sample',
          style: TextStyle(fontSize: 30),
          minFontSize: 6,
          maxLines: 1,
        ),
        width: 120,
      ),
    );
    final double narrowSize =
        tester.widget<Text>(find.byType(Text)).style!.fontSize!;
    expect(narrowSize, lessThan(wideSize));

    await tester.pumpWidget(
      _wrap(
        const AutoSizeText(
          'Resizable text sample',
          style: TextStyle(fontSize: 30),
          minFontSize: 6,
          maxLines: 1,
        ),
        width: 300,
      ),
    );
    final double regrownSize =
        tester.widget<Text>(find.byType(Text)).style!.fontSize!;
    expect(regrownSize, wideSize);
  });

  testWidgets('inherits DefaultTextStyle and respects inherit: false',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 28, color: Colors.teal),
          child: AutoSizeText('Inherited'),
        ),
      ),
    );
    final Text inheritedText = tester.widget<Text>(find.byType(Text));
    expect(inheritedText.style!.color, Colors.teal);
    expect(inheritedText.style!.fontSize, 28);

    await tester.pumpWidget(
      _wrap(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 28, color: Colors.teal),
          child: AutoSizeText(
            'Not Inherited',
            style: TextStyle(inherit: false, color: Colors.black),
          ),
        ),
      ),
    );
    final Text nonInheritedText = tester.widget<Text>(find.byType(Text));
    expect(nonInheritedText.style!.color, Colors.black);
    expect(nonInheritedText.style!.fontSize, 14);
  });

  testWidgets('uses DefaultTextStyle.maxLines when maxLines is null',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const DefaultTextStyle(
          style: TextStyle(fontSize: 24),
          maxLines: 1,
          child: AutoSizeText(
            'A long line that should shrink because DefaultTextStyle.maxLines is 1',
            minFontSize: 6,
          ),
        ),
        width: 150,
      ),
    );

    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.maxLines, 1);
    expect(text.style!.fontSize, lessThan(24));
  });

  testWidgets('shows overflowReplacement only when text does not fit',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const AutoSizeText(
          'Fits',
          style: TextStyle(fontSize: 20),
          minFontSize: 12,
          overflowReplacement: Text('Too long'),
        ),
        width: 200,
        height: 50,
      ),
    );
    expect(find.text('Too long'), findsNothing);
    expect(find.text('Fits'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        const AutoSizeText(
          'This text definitely does not fit at minFontSize 12 inside 40px',
          style: TextStyle(fontSize: 20),
          minFontSize: 12,
          maxLines: 1,
          overflowReplacement: Text('Too long'),
        ),
        width: 40,
        height: 30,
      ),
    );
    expect(find.text('Too long'), findsOneWidget);
  });

  testWidgets('AutoSizeText.rich preserves child spans relative sizes',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const AutoSizeText.rich(
          TextSpan(
            text: 'Base ',
            children: <InlineSpan>[
              TextSpan(
                text: 'Double',
                style: TextStyle(fontSize: 40),
              ),
            ],
          ),
          style: TextStyle(fontSize: 20),
          minFontSize: 6,
          maxLines: 1,
        ),
        width: 140,
      ),
    );

    final Text richText = tester.widget<Text>(find.byType(Text));
    final TextSpan rootSpan = richText.textSpan! as TextSpan;
    final TextSpan innerSpan = rootSpan.children!.first as TextSpan;
    final TextSpan childSpan = innerSpan.children!.first as TextSpan;
    final double rootSize = richText.style!.fontSize!;
    expect(rootSize, lessThan(20));
    expect(childSpan.style!.fontSize, closeTo(rootSize * 2, 0.01));
  });

  testWidgets(
      'passes textAlign, semanticsLabel, textKey, overflow, softWrap, locale',
      (WidgetTester tester) async {
    const Key textKey = Key('inner-text');
    const Locale locale = Locale('en', 'GB');

    await tester.pumpWidget(
      _wrap(
        const AutoSizeText(
          'Pass through',
          textKey: textKey,
          textAlign: TextAlign.right,
          semanticsLabel: 'Accessible label',
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          locale: locale,
          selectionColor: Colors.amber,
        ),
      ),
    );

    final Text text = tester.widget<Text>(find.byKey(textKey));
    expect(text.textAlign, TextAlign.right);
    expect(text.semanticsLabel, 'Accessible label');
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.softWrap, isFalse);
    expect(text.locale, locale);
    expect(text.selectionColor, Colors.amber);
  });

  testWidgets('debug asserts fire for invalid parameters',
      (WidgetTester tester) async {
    expect(
      () => AutoSizeText('a', stepGranularity: 0.05),
      throwsAssertionError,
    );
    expect(
      () => AutoSizeText('a', minFontSize: -1),
      throwsAssertionError,
    );
    expect(
      () => AutoSizeText('a', minFontSize: 0, maxFontSize: 0),
      throwsAssertionError,
    );
    expect(
      () => AutoSizeText('a', minFontSize: 20, maxFontSize: 10),
      throwsAssertionError,
    );
    expect(
      () => AutoSizeText('a', maxLines: 0),
      throwsAssertionError,
    );
    expect(
      () => AutoSizeText.rich(const TextSpan(text: 'a'), stepGranularity: 0.05),
      throwsAssertionError,
    );
    expect(
      () => AutoSizeText.rich(const TextSpan(text: 'a'), minFontSize: -1),
      throwsAssertionError,
    );
    expect(
      () => AutoSizeText.rich(
        const TextSpan(text: 'a'),
        minFontSize: 0,
        maxFontSize: 0,
      ),
      throwsAssertionError,
    );
    expect(
      () => AutoSizeText.rich(
        const TextSpan(text: 'a'),
        minFontSize: 20,
        maxFontSize: 10,
      ),
      throwsAssertionError,
    );
    expect(
      () => AutoSizeText.rich(const TextSpan(text: 'a'), maxLines: 0),
      throwsAssertionError,
    );

    // Runtime-checked assertions (list order / empty / step multiples).
    await tester.pumpWidget(
      _wrap(
        const AutoSizeText('a', presetFontSizes: <double>[]),
      ),
    );
    expect(tester.takeException(), isAssertionError);

    await tester.pumpWidget(
      _wrap(
        const AutoSizeText('a', presetFontSizes: <double>[10, 20]),
      ),
    );
    expect(tester.takeException(), isAssertionError);

    await tester.pumpWidget(
      _wrap(
        const AutoSizeText('a', minFontSize: 12.3, stepGranularity: 1),
      ),
    );
    expect(tester.takeException(), isAssertionError);

    await tester.pumpWidget(
      _wrap(
        const AutoSizeText('a',
            minFontSize: 12, maxFontSize: 20.3, stepGranularity: 1),
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('reuses cached solve result on identical rebuild',
      (WidgetTester tester) async {
    int builds = 0;
    late StateSetter setOuterState;

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            setOuterState = setState;
            builds++;
            // ignore: prefer_const_constructors
            return AutoSizeText(
              'Cached rebuild',
              style: const TextStyle(fontSize: 24),
              presetFontSizes: const <double>[24, 18, 12],
            );
          },
        ),
      ),
    );
    expect(builds, 1);

    setOuterState(() {});
    await tester.pump();
    expect(builds, 2);
    expect(tester.widget<Text>(find.byType(Text)).style!.fontSize, 24);
  });
}
