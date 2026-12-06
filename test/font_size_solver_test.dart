import 'package:auto_size_text_next/src/font_size_solver.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const TextStyle baseStyle = TextStyle(fontSize: 40);

  group('FontSizeSolver', () {
    test('returns maxFontSize when text easily fits', () {
      final ({double fontSize, bool fits}) result = FontSizeSolver.solve(
        span: const TextSpan(text: 'Hi', style: baseStyle),
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 200),
        textScaler: TextScaler.noScaling,
        minFontSize: 12,
        maxFontSize: 40,
        stepGranularity: 1,
        maxLines: 1,
      );

      expect(result.fits, isTrue);
      expect(result.fontSize, 40);
    });

    test('returns minFontSize with fits == false when text cannot fit', () {
      final ({double fontSize, bool fits}) result = FontSizeSolver.solve(
        span: const TextSpan(
          text: 'This is a very long string that cannot fit in 40px at 12pt.',
          style: baseStyle,
        ),
        constraints: const BoxConstraints(maxWidth: 40, maxHeight: 20),
        textScaler: TextScaler.noScaling,
        minFontSize: 12,
        maxFontSize: 40,
        stepGranularity: 1,
        maxLines: 1,
      );

      expect(result.fits, isFalse);
      expect(result.fontSize, 12);
    });

    test(
        'returns largest fitting size where size fits and size + step does not',
        () {
      const BoxConstraints constraints =
          BoxConstraints(maxWidth: 150, maxHeight: 100);
      const TextSpan span = TextSpan(text: 'Hello World', style: baseStyle);

      final ({double fontSize, bool fits}) result = FontSizeSolver.solve(
        span: span,
        constraints: constraints,
        textScaler: TextScaler.noScaling,
        minFontSize: 8,
        maxFontSize: 40,
        stepGranularity: 1,
        maxLines: 1,
      );

      expect(result.fits, isTrue);
      expect(result.fontSize, greaterThanOrEqualTo(8));
      expect(result.fontSize, lessThan(40));

      // Verify size + 1 does not fit.
      final ({double fontSize, bool fits}) nextStep = FontSizeSolver.solve(
        span: span,
        constraints: constraints,
        textScaler: TextScaler.noScaling,
        minFontSize: result.fontSize + 1,
        maxFontSize: result.fontSize + 1,
        stepGranularity: 1,
        maxLines: 1,
      );
      expect(nextStep.fits, isFalse);
    });

    test('respects stepGranularity of 0.5', () {
      final ({double fontSize, bool fits}) result = FontSizeSolver.solve(
        span: const TextSpan(text: 'Step test', style: baseStyle),
        constraints: const BoxConstraints(maxWidth: 120, maxHeight: 100),
        textScaler: TextScaler.noScaling,
        minFontSize: 8,
        maxFontSize: 40,
        stepGranularity: 0.5,
        maxLines: 1,
      );

      expect(result.fits, isTrue);
      expect((result.fontSize * 2) % 1, 0);
    });

    test(
        'presetFontSizes picks first fitting preset or last with fits == false',
        () {
      const TextSpan span = TextSpan(
        text: 'Preset sizing check',
        style: baseStyle,
      );

      final ({double fontSize, bool fits}) fitsSecond = FontSizeSolver.solve(
        span: span,
        constraints: const BoxConstraints(maxWidth: 250, maxHeight: 100),
        textScaler: TextScaler.noScaling,
        minFontSize: 12,
        maxFontSize: double.infinity,
        stepGranularity: 1,
        presetFontSizes: const <double>[60, 12, 8],
        maxLines: 1,
      );
      expect(fitsSecond.fits, isTrue);
      expect(fitsSecond.fontSize, 12);

      final ({double fontSize, bool fits}) noneFits = FontSizeSolver.solve(
        span: span,
        constraints: const BoxConstraints(maxWidth: 30, maxHeight: 20),
        textScaler: TextScaler.noScaling,
        minFontSize: 12,
        maxFontSize: double.infinity,
        stepGranularity: 1,
        presetFontSizes: const <double>[40, 20, 14],
        maxLines: 1,
      );
      expect(noneFits.fits, isFalse);
      expect(noneFits.fontSize, 14);
    });

    test('maxLines: 1 vs null gives different results for long text', () {
      const TextSpan span = TextSpan(
        text: 'One two three four five six seven eight nine ten',
        style: baseStyle,
      );
      const BoxConstraints constraints =
          BoxConstraints(maxWidth: 200, maxHeight: 200);

      final ({double fontSize, bool fits}) singleLine = FontSizeSolver.solve(
        span: span,
        constraints: constraints,
        textScaler: TextScaler.noScaling,
        minFontSize: 6,
        maxFontSize: 40,
        stepGranularity: 1,
        maxLines: 1,
      );

      final ({double fontSize, bool fits}) multiLine = FontSizeSolver.solve(
        span: span,
        constraints: constraints,
        textScaler: TextScaler.noScaling,
        minFontSize: 6,
        maxFontSize: 40,
        stepGranularity: 1,
        maxLines: null,
      );

      expect(multiLine.fontSize, greaterThan(singleLine.fontSize));
    });

    test('wrapWords: false rejects size where a single word breaks', () {
      const TextSpan span = TextSpan(
        text: 'Supercalifragilistic',
        style: baseStyle,
      );
      const BoxConstraints constraints =
          BoxConstraints(maxWidth: 160, maxHeight: 200);

      final ({double fontSize, bool fits}) wrapped = FontSizeSolver.solve(
        span: span,
        constraints: constraints,
        textScaler: TextScaler.noScaling,
        minFontSize: 6,
        maxFontSize: 40,
        stepGranularity: 1,
        wrapWords: true,
      );

      final ({double fontSize, bool fits}) unwrapped = FontSizeSolver.solve(
        span: span,
        constraints: constraints,
        textScaler: TextScaler.noScaling,
        minFontSize: 6,
        maxFontSize: 40,
        stepGranularity: 1,
        wrapWords: false,
      );

      expect(unwrapped.fontSize, lessThan(wrapped.fontSize));
    });

    test('handles unbounded, zero, empty, and whitespace edge cases safely',
        () {
      final ({double fontSize, bool fits}) infWidth = FontSizeSolver.solve(
        span: const TextSpan(text: 'Hello', style: baseStyle),
        constraints:
            const BoxConstraints(maxWidth: double.infinity, maxHeight: 100),
        textScaler: TextScaler.noScaling,
        minFontSize: 12,
        maxFontSize: 40,
        stepGranularity: 1,
      );
      expect(infWidth.fontSize, 40);
      expect(infWidth.fontSize.isFinite, isTrue);

      final ({double fontSize, bool fits}) zeroWidth = FontSizeSolver.solve(
        span: const TextSpan(text: 'Hello', style: baseStyle),
        constraints: const BoxConstraints(maxWidth: 0, maxHeight: 100),
        textScaler: TextScaler.noScaling,
        minFontSize: 12,
        maxFontSize: 40,
        stepGranularity: 1,
      );
      expect(zeroWidth.fontSize.isFinite, isTrue);

      final ({double fontSize, bool fits}) zeroHeight = FontSizeSolver.solve(
        span: const TextSpan(text: 'Hello', style: baseStyle),
        constraints: const BoxConstraints(maxWidth: 100, maxHeight: 0),
        textScaler: TextScaler.noScaling,
        minFontSize: 12,
        maxFontSize: 40,
        stepGranularity: 1,
      );
      expect(zeroHeight.fontSize, 12);
      expect(zeroHeight.fits, isFalse);
      expect(zeroHeight.fontSize.isFinite, isTrue);

      final ({double fontSize, bool fits}) emptyText = FontSizeSolver.solve(
        span: const TextSpan(text: '', style: baseStyle),
        constraints: const BoxConstraints(maxWidth: 100, maxHeight: 100),
        textScaler: TextScaler.noScaling,
        minFontSize: 12,
        maxFontSize: 40,
        stepGranularity: 1,
      );
      expect(emptyText.fontSize, 40);
      expect(emptyText.fits, isTrue);

      final ({double fontSize, bool fits}) whitespaceText =
          FontSizeSolver.solve(
        span: const TextSpan(text: '   \n  ', style: baseStyle),
        constraints: const BoxConstraints(maxWidth: 100, maxHeight: 100),
        textScaler: TextScaler.noScaling,
        minFontSize: 12,
        maxFontSize: 40,
        stepGranularity: 1,
        wrapWords: false,
      );
      expect(whitespaceText.fontSize.isFinite, isTrue);
    });
  });
}
