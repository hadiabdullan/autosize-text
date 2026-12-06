import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('Example app renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AutoSizeTextExampleApp());
    expect(find.text('autosize_text Demo'), findsOneWidget);
  });
}
