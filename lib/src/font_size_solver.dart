import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Pure sizing logic for [AutoSizeText] without any [BuildContext] dependency.
class FontSizeSolver {
  const FontSizeSolver._();

  static const double _epsilon = 1e-9;

  /// Solves for the largest unscaled font size that fits within [constraints].
  ///
  /// Returns `(fontSize, fits)`. `fontSize` is unscaled; [textScaler] is
  /// applied during measurement.
  static ({double fontSize, bool fits}) solve({
    required InlineSpan span,
    required BoxConstraints constraints,
    required TextScaler textScaler,
    required double minFontSize,
    required double maxFontSize,
    required double stepGranularity,
    List<double>? presetFontSizes,
    int? maxLines,
    bool wrapWords = true,
    TextAlign textAlign = TextAlign.start,
    TextDirection textDirection = TextDirection.ltr,
    Locale? locale,
    StrutStyle? strutStyle,
  }) {
    assert(
      presetFontSizes == null || presetFontSizes.isNotEmpty,
      'presetFontSizes must not be empty.',
    );

    final double baseFontSize = span.style?.fontSize ?? 14.0;
    final double safeMaxFontSize = maxFontSize.isFinite
        ? maxFontSize
        : (presetFontSizes != null && presetFontSizes.isNotEmpty
            ? presetFontSizes.first
            : baseFontSize);

    // Unbounded constraints guard: avoid Infinity/NaN crashes and unnecessary
    // layout loops when width is non-finite/non-positive or both height and
    // maxLines are unbounded.
    if (!constraints.maxWidth.isFinite ||
        constraints.maxWidth <= 0 ||
        (!constraints.maxHeight.isFinite && maxLines == null)) {
      return (fontSize: safeMaxFontSize, fits: true);
    }

    bool checkFits(double candidateSize) {
      final InlineSpan scaledSpan =
          scaleSpan(span, candidateSize, baseFontSize);
      final TextPainter textPainter = TextPainter(
        text: scaledSpan,
        textAlign: textAlign,
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: maxLines,
        locale: locale,
        strutStyle: strutStyle,
      );

      try {
        textPainter.layout(maxWidth: constraints.maxWidth);

        if (textPainter.didExceedMaxLines ||
            textPainter.height > constraints.maxHeight ||
            textPainter.width > constraints.maxWidth) {
          return false;
        }
      } finally {
        textPainter.dispose();
      }

      if (!wrapWords) {
        final String plainText = span.toPlainText(
          includeSemanticsLabels: false,
          includePlaceholders: false,
        );
        final TextStyle wordStyle =
            span.style?.copyWith(fontSize: candidateSize) ??
                TextStyle(fontSize: candidateSize);
        for (final String word in plainText.trim().split(RegExp(r'\s+'))) {
          if (word.isEmpty) {
            continue;
          }
          final TextPainter wordPainter = TextPainter(
            text: TextSpan(text: word, style: wordStyle),
            textAlign: textAlign,
            textDirection: textDirection,
            textScaler: textScaler,
            maxLines: 1,
            locale: locale,
            strutStyle: strutStyle,
          );
          try {
            wordPainter.layout();
            if (wordPainter.width > constraints.maxWidth) {
              return false;
            }
          } finally {
            wordPainter.dispose();
          }
        }
      }

      return true;
    }

    if (presetFontSizes != null) {
      for (final double preset in presetFontSizes) {
        if (checkFits(preset)) {
          return (fontSize: preset, fits: true);
        }
      }
      return (fontSize: presetFontSizes.last, fits: false);
    }

    if (safeMaxFontSize <= minFontSize) {
      return (fontSize: minFontSize, fits: checkFits(minFontSize));
    }

    final int maxIndex =
        (((safeMaxFontSize - minFontSize) / stepGranularity) + _epsilon)
            .floor();

    int low = 0;
    int high = maxIndex;
    bool anyFits = false;
    double bestSize = minFontSize;

    while (low <= high) {
      final int mid = (low + high) ~/ 2;
      final double candidate =
          math.min(safeMaxFontSize, minFontSize + mid * stepGranularity);
      if (checkFits(candidate)) {
        anyFits = true;
        bestSize = candidate;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }

    return (fontSize: bestSize, fits: anyFits);
  }

  /// Scales [span] so its root has [targetFontSize] and any child [TextSpan]
  /// with an explicit `fontSize` scales proportionally relative to
  /// [baseFontSize].
  static InlineSpan scaleSpan(
    InlineSpan span,
    double targetFontSize,
    double baseFontSize,
  ) {
    final double factor =
        baseFontSize > 0 ? targetFontSize / baseFontSize : 1.0;

    InlineSpan scaleChild(InlineSpan child) {
      if (child is TextSpan) {
        final TextStyle? childStyle = child.style;
        final TextStyle? updatedStyle = childStyle?.fontSize != null
            ? childStyle!.copyWith(fontSize: childStyle.fontSize! * factor)
            : childStyle;
        return TextSpan(
          text: child.text,
          children: child.children?.map(scaleChild).toList(growable: false),
          style: updatedStyle,
          recognizer: child.recognizer,
          mouseCursor: child.mouseCursor,
          onEnter: child.onEnter,
          onExit: child.onExit,
          semanticsLabel: child.semanticsLabel,
          locale: child.locale,
          spellOut: child.spellOut,
        );
      }
      return child;
    }

    if (span is TextSpan) {
      final TextStyle rootStyle =
          span.style?.copyWith(fontSize: targetFontSize) ??
              TextStyle(fontSize: targetFontSize);
      return TextSpan(
        text: span.text,
        children: span.children?.map(scaleChild).toList(growable: false),
        style: rootStyle,
        recognizer: span.recognizer,
        mouseCursor: span.mouseCursor,
        onEnter: span.onEnter,
        onExit: span.onExit,
        semanticsLabel: span.semanticsLabel,
        locale: span.locale,
        spellOut: span.spellOut,
      );
    }

    return span;
  }
}
