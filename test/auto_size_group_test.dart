import 'package:auto_size_text_next/auto_size_text_next.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('three members render at the same smallest size',
      (WidgetTester tester) async {
    final AutoSizeGroup group = AutoSizeGroup();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              SizedBox(
                width: 120,
                child: AutoSizeText(
                  'OK',
                  key: const Key('t1'),
                  group: group,
                  style: const TextStyle(fontSize: 30),
                  minFontSize: 6,
                  maxLines: 1,
                ),
              ),
              SizedBox(
                width: 120,
                child: AutoSizeText(
                  'Medium Text',
                  key: const Key('t2'),
                  group: group,
                  style: const TextStyle(fontSize: 30),
                  minFontSize: 6,
                  maxLines: 1,
                ),
              ),
              SizedBox(
                width: 120,
                child: AutoSizeText(
                  'Very Long Button Label Here',
                  key: const Key('t3'),
                  group: group,
                  style: const TextStyle(fontSize: 30),
                  minFontSize: 6,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump();
    expect(tester.takeException(), isNull);

    final double size1 = tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const Key('t1')),
            matching: find.byType(Text),
          ),
        )
        .style!
        .fontSize!;
    final double size2 = tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const Key('t2')),
            matching: find.byType(Text),
          ),
        )
        .style!
        .fontSize!;
    final double size3 = tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const Key('t3')),
            matching: find.byType(Text),
          ),
        )
        .style!
        .fontSize!;

    expect(size1, size3);
    expect(size2, size3);
    expect(size3, lessThan(30));
  });

  testWidgets('removing smallest member lets others grow back',
      (WidgetTester tester) async {
    final AutoSizeGroup group = AutoSizeGroup();

    Widget buildTree({required bool includeLong}) {
      return MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              SizedBox(
                width: 120,
                child: AutoSizeText(
                  'OK',
                  key: const Key('t1'),
                  group: group,
                  style: const TextStyle(fontSize: 30),
                  minFontSize: 6,
                  maxLines: 1,
                ),
              ),
              if (includeLong)
                SizedBox(
                  width: 120,
                  child: AutoSizeText(
                    'Very Long Button Label Here',
                    key: const Key('t3'),
                    group: group,
                    style: const TextStyle(fontSize: 30),
                    minFontSize: 6,
                    maxLines: 1,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    await tester.pumpWidget(buildTree(includeLong: true));
    await tester.pump();
    final double smallSize = tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const Key('t1')),
            matching: find.byType(Text),
          ),
        )
        .style!
        .fontSize!;

    await tester.pumpWidget(buildTree(includeLong: false));
    await tester.pump();
    expect(tester.takeException(), isNull);

    final double grownSize = tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const Key('t1')),
            matching: find.byType(Text),
          ),
        )
        .style!
        .fontSize!;

    expect(grownSize, greaterThan(smallSize));
    expect(grownSize, 30);
  });

  testWidgets('disposing all members leaves group empty without throwing',
      (WidgetTester tester) async {
    final AutoSizeGroup group = AutoSizeGroup();

    await tester.pumpWidget(
      MaterialApp(
        home: AutoSizeText(
          'Member',
          group: group,
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
    await tester.pump();
    expect(group.fontSize, 20);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(group.fontSize, double.infinity);
  });

  testWidgets('switching group unregisters from old group',
      (WidgetTester tester) async {
    final AutoSizeGroup groupA = AutoSizeGroup();
    final AutoSizeGroup groupB = AutoSizeGroup();

    await tester.pumpWidget(
      MaterialApp(
        home: AutoSizeText(
          'Switch',
          group: groupA,
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
    expect(groupA.fontSize, 20);

    await tester.pumpWidget(
      MaterialApp(
        home: AutoSizeText(
          'Switch',
          group: groupB,
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
    expect(groupA.fontSize, double.infinity);
    expect(groupB.fontSize, 20);
  });
}
