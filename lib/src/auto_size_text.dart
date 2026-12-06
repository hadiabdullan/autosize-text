import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'auto_size_group.dart';
import 'font_size_solver.dart';

/// A Flutter widget that automatically resizes its text to fit perfectly within
/// its bounds.
class AutoSizeText extends StatefulWidget {
  /// Creates an [AutoSizeText] widget with plain [data].
  const AutoSizeText(
    String this.data, {
    super.key,
    this.textKey,
    this.style,
    this.strutStyle,
    this.minFontSize = 12,
    this.maxFontSize = double.infinity,
    this.stepGranularity = 1,
    this.presetFontSizes,
    this.group,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.wrapWords = true,
    this.overflow,
    this.overflowReplacement,
    @Deprecated(
      'Use textScaler instead. '
      'This feature was deprecated after v3.12.0-1.0.pre.',
    )
    this.textScaleFactor,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.selectionColor,
  })  : textSpan = null,
        assert(
          stepGranularity >= 0.1,
          'stepGranularity must be at least 0.1.',
        ),
        assert(minFontSize >= 0, 'minFontSize must be >= 0.'),
        assert(maxFontSize > 0, 'maxFontSize must be > 0.'),
        assert(
          presetFontSizes != null || minFontSize <= maxFontSize,
          'minFontSize must be <= maxFontSize when presetFontSizes is null.',
        ),
        assert(
          maxLines == null || maxLines > 0,
          'maxLines must be null or > 0.',
        );

  /// Creates an [AutoSizeText] widget with a [textSpan].
  const AutoSizeText.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.textKey,
    this.style,
    this.strutStyle,
    this.minFontSize = 12,
    this.maxFontSize = double.infinity,
    this.stepGranularity = 1,
    this.presetFontSizes,
    this.group,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.wrapWords = true,
    this.overflow,
    this.overflowReplacement,
    @Deprecated(
      'Use textScaler instead. '
      'This feature was deprecated after v3.12.0-1.0.pre.',
    )
    this.textScaleFactor,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.selectionColor,
  })  : data = null,
        assert(
          stepGranularity >= 0.1,
          'stepGranularity must be at least 0.1.',
        ),
        assert(minFontSize >= 0, 'minFontSize must be >= 0.'),
        assert(maxFontSize > 0, 'maxFontSize must be > 0.'),
        assert(
          presetFontSizes != null || minFontSize <= maxFontSize,
          'minFontSize must be <= maxFontSize when presetFontSizes is null.',
        ),
        assert(
          maxLines == null || maxLines > 0,
          'maxLines must be null or > 0.',
        );

  /// The text to display as a plain string.
  final String? data;

  /// The text to display as an [InlineSpan].
  final InlineSpan? textSpan;

  /// Sets the [Key] for the resulting [Text] widget.
  final Key? textKey;

  /// If non-null, the style to use for this text.
  final TextStyle? style;

  /// The strut style to use for this text.
  final StrutStyle? strutStyle;

  /// The minimum text size constraint to be used when auto-sizing text.
  ///
  /// Ignored if [presetFontSizes] is set.
  final double minFontSize;

  /// The maximum text size constraint to be used when auto-sizing text.
  ///
  /// The effective maximum is `min(maxFontSize, style.fontSize ?? 14)`.
  final double maxFontSize;

  /// The step size in which the font size is adapted to constraints.
  final double stepGranularity;

  /// Predefined font sizes to try in descending order.
  final List<double>? presetFontSizes;

  /// Synchronizes the font size of multiple [AutoSizeText]s.
  final AutoSizeGroup? group;

  /// How the text should be aligned horizontally.
  final TextAlign? textAlign;

  /// The directionality of the text.
  final TextDirection? textDirection;

  /// Used to select a font when the same Unicode character can be rendered
  /// differently depending on the locale.
  final Locale? locale;

  /// Whether the text should break at soft line breaks.
  final bool? softWrap;

  /// Whether words which don't fit in one line should be wrapped.
  final bool wrapWords;

  /// How visual overflow should be handled.
  final TextOverflow? overflow;

  /// Widget to display instead of the text if it still does not fit at the
  /// minimum font size.
  final Widget? overflowReplacement;

  /// Deprecated. Use [textScaler] instead.
  @Deprecated(
    'Use textScaler instead. '
    'This feature was deprecated after v3.12.0-1.0.pre.',
  )
  final double? textScaleFactor;

  /// The font scaling strategy to use for laying out and rendering the text.
  ///
  /// Takes priority over [textScaleFactor] and `MediaQuery.textScalerOf`.
  final TextScaler? textScaler;

  /// An optional maximum number of lines for the text to span.
  final int? maxLines;

  /// An alternative semantics label for this text.
  final String? semanticsLabel;

  /// The color to use when painting the selection.
  final Color? selectionColor;

  @override
  State<AutoSizeText> createState() => _AutoSizeTextState();
}

class _AutoSizeTextState extends State<AutoSizeText> {
  static const double _defaultFontSize = 14.0;
  static const double _epsilon = 1e-9;

  _SolveCacheKey? _lastKey;
  ({double fontSize, bool fits})? _lastResult;

  @override
  void initState() {
    super.initState();
    _assertRuntimeInvariants();
  }

  @override
  void didUpdateWidget(covariant AutoSizeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.group != widget.group) {
      oldWidget.group?.remove(this);
    }
    _assertRuntimeInvariants();
  }

  @override
  void dispose() {
    widget.group?.remove(this);
    super.dispose();
  }

  void _assertRuntimeInvariants() {
    assert(() {
      if (widget.presetFontSizes != null) {
        final List<double> presets = widget.presetFontSizes!;
        if (presets.isEmpty) {
          throw AssertionError('presetFontSizes must not be empty.');
        }
        for (int i = 1; i < presets.length; i++) {
          if (presets[i] > presets[i - 1]) {
            throw AssertionError(
              'presetFontSizes must be sorted in descending order.',
            );
          }
        }
      } else {
        if (!_isMultipleOf(widget.minFontSize, widget.stepGranularity)) {
          throw AssertionError(
            'minFontSize (${widget.minFontSize}) must be a multiple of '
            'stepGranularity (${widget.stepGranularity}).',
          );
        }
        if (widget.maxFontSize.isFinite &&
            !_isMultipleOf(widget.maxFontSize, widget.stepGranularity)) {
          throw AssertionError(
            'maxFontSize (${widget.maxFontSize}) must be a multiple of '
            'stepGranularity (${widget.stepGranularity}).',
          );
        }
      }
      return true;
    }());
  }

  static bool _isMultipleOf(double value, double step) {
    final double ratio = value / step;
    return (ratio - ratio.round()).abs() < _epsilon;
  }

  void _markNeedsBuild() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final DefaultTextStyle defaultTextStyle = DefaultTextStyle.of(context);
    TextStyle? style = widget.style;
    if (widget.style == null || widget.style!.inherit) {
      style = defaultTextStyle.style.merge(widget.style);
    }
    if (style!.fontSize == null) {
      style = style.copyWith(fontSize: _defaultFontSize);
    }

    // ignore: deprecated_member_use_from_same_package
    final double? legacyScaleFactor = widget.textScaleFactor;
    final TextScaler textScaler = widget.textScaler ??
        (legacyScaleFactor != null
            ? TextScaler.linear(legacyScaleFactor)
            : MediaQuery.textScalerOf(context));

    final int? maxLines = widget.maxLines ?? defaultTextStyle.maxLines;
    final TextAlign effectiveTextAlign =
        widget.textAlign ?? defaultTextStyle.textAlign ?? TextAlign.start;
    final TextDirection effectiveTextDirection = widget.textDirection ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;
    final Locale? effectiveLocale =
        widget.locale ?? Localizations.maybeLocaleOf(context);

    final double baseFontSize = style.fontSize!;
    final double effectiveMaxFontSize =
        math.min(widget.maxFontSize, baseFontSize);

    final InlineSpan baseSpan = widget.data != null
        ? TextSpan(text: widget.data, style: style)
        : TextSpan(
            style: style,
            children: <InlineSpan>[widget.textSpan!],
          );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final _SolveCacheKey cacheKey = _SolveCacheKey(
          span: baseSpan,
          constraints: constraints,
          textScaler: textScaler,
          minFontSize: widget.minFontSize,
          maxFontSize: effectiveMaxFontSize,
          stepGranularity: widget.stepGranularity,
          presetFontSizes: widget.presetFontSizes,
          maxLines: maxLines,
          wrapWords: widget.wrapWords,
          textAlign: effectiveTextAlign,
          textDirection: effectiveTextDirection,
          locale: effectiveLocale,
          strutStyle: widget.strutStyle,
        );

        final ({double fontSize, bool fits}) result;
        if (_lastKey == cacheKey && _lastResult != null) {
          result = _lastResult!;
        } else {
          result = FontSizeSolver.solve(
            span: baseSpan,
            constraints: constraints,
            textScaler: textScaler,
            minFontSize: widget.minFontSize,
            maxFontSize: effectiveMaxFontSize,
            stepGranularity: widget.stepGranularity,
            presetFontSizes: widget.presetFontSizes,
            maxLines: maxLines,
            wrapWords: widget.wrapWords,
            textAlign: effectiveTextAlign,
            textDirection: effectiveTextDirection,
            locale: effectiveLocale,
            strutStyle: widget.strutStyle,
          );
          _lastKey = cacheKey;
          _lastResult = result;
        }

        double renderFontSize = result.fontSize;
        if (widget.group != null) {
          widget.group!.updateFontSize(this, result.fontSize, _markNeedsBuild);
          final double groupFontSize = widget.group!.fontSize;
          if (groupFontSize.isFinite && groupFontSize < renderFontSize) {
            renderFontSize = groupFontSize;
          }
        }

        if (!result.fits && widget.overflowReplacement != null) {
          return widget.overflowReplacement!;
        }

        if (widget.data != null) {
          return Text(
            widget.data!,
            key: widget.textKey,
            style: style!.copyWith(fontSize: renderFontSize),
            strutStyle: widget.strutStyle,
            textAlign: widget.textAlign,
            textDirection: widget.textDirection,
            locale: widget.locale,
            softWrap: widget.softWrap,
            overflow: widget.overflow,
            textScaler: textScaler,
            maxLines: maxLines,
            semanticsLabel: widget.semanticsLabel,
            selectionColor: widget.selectionColor,
          );
        }

        final InlineSpan scaledSpan = FontSizeSolver.scaleSpan(
          baseSpan,
          renderFontSize,
          baseFontSize,
        );

        return Text.rich(
          scaledSpan,
          key: widget.textKey,
          style: style!.copyWith(fontSize: renderFontSize),
          strutStyle: widget.strutStyle,
          textAlign: widget.textAlign,
          textDirection: widget.textDirection,
          locale: widget.locale,
          softWrap: widget.softWrap,
          overflow: widget.overflow,
          textScaler: textScaler,
          maxLines: maxLines,
          semanticsLabel: widget.semanticsLabel,
          selectionColor: widget.selectionColor,
        );
      },
    );
  }
}

@immutable
class _SolveCacheKey {
  const _SolveCacheKey({
    required this.span,
    required this.constraints,
    required this.textScaler,
    required this.minFontSize,
    required this.maxFontSize,
    required this.stepGranularity,
    required this.presetFontSizes,
    required this.maxLines,
    required this.wrapWords,
    required this.textAlign,
    required this.textDirection,
    required this.locale,
    required this.strutStyle,
  });

  final InlineSpan span;
  final BoxConstraints constraints;
  final TextScaler textScaler;
  final double minFontSize;
  final double maxFontSize;
  final double stepGranularity;
  final List<double>? presetFontSizes;
  final int? maxLines;
  final bool wrapWords;
  final TextAlign textAlign;
  final TextDirection textDirection;
  final Locale? locale;
  final StrutStyle? strutStyle;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is _SolveCacheKey &&
        other.span == span &&
        other.constraints == constraints &&
        other.textScaler == textScaler &&
        other.minFontSize == minFontSize &&
        other.maxFontSize == maxFontSize &&
        other.stepGranularity == stepGranularity &&
        listEquals(other.presetFontSizes, presetFontSizes) &&
        other.maxLines == maxLines &&
        other.wrapWords == wrapWords &&
        other.textAlign == textAlign &&
        other.textDirection == textDirection &&
        other.locale == locale &&
        other.strutStyle == strutStyle;
  }

  @override
  int get hashCode => Object.hash(
        span,
        constraints,
        textScaler,
        minFontSize,
        maxFontSize,
        stepGranularity,
        presetFontSizes == null ? null : Object.hashAll(presetFontSizes!),
        maxLines,
        wrapWords,
        textAlign,
        textDirection,
        locale,
        strutStyle,
      );
}
