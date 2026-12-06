# auto_size_text_next

[![pub package](https://img.shields.io/pub/v/auto_size_text_next.svg)](https://pub.dev/packages/auto_size_text_next)
[![CI](https://github.com/hadiabdullan/autosize-text/actions/workflows/ci.yml/badge.svg)](https://github.com/hadiabdullan/autosize-text/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Text widget that automatically resizes its font to fit its bounds. A maintained, drop-in successor to `auto_size_text`.

## Why this package

- **`TextScaler` support:** Uses Flutter's `TextScaler` (including nonlinear accessibility scaling) instead of the deprecated `textScaleFactor`.
- **No `TextPainter` leaks:** Every `TextPainter` created during layout measurement is disposed in a `finally` block.
- **No Infinity/NaN crashes:** Safely handles unbounded constraints (e.g. inside a `Row` without `Expanded` or a `ListView`) and zero-sized boxes.
- **Pure Dart & Flutter:** Zero platform-specific imports (`dart:io` / `dart:html`), supporting Android, iOS, macOS, Windows, Linux, Web, and WebAssembly (Wasm).
- **Thoroughly tested:** Unit, widget, `TextScaler`, `AutoSizeGroup`, edge-case, and `leak_tracker` tests included.

## Quick start

Add `auto_size_text_next` to your `pubspec.yaml`:

```yaml
dependencies:
  auto_size_text_next: ^0.1.0
```

Use `AutoSizeText` just like `Text`:

```dart
import 'package:auto_size_text_next/auto_size_text_next.dart';

const AutoSizeText(
  'The text to display',
  style: TextStyle(fontSize: 24),
  minFontSize: 12,
  maxLines: 2,
);
```

## Parameters

| Parameter | Description |
| --- | --- |
| `style` | Base `TextStyle`, merged with `DefaultTextStyle` (unless `inherit: false`). |
| `minFontSize` | Minimum font size to shrink to (default `12`). Ignored when `presetFontSizes` is set. |
| `maxFontSize` | Maximum font size (default `double.infinity`; effective max is `min(maxFontSize, style.fontSize ?? 14)`). |
| `stepGranularity` | Step size when searching for the best fit (default `1`, minimum `0.1`). |
| `presetFontSizes` | Descending list of exact font sizes to try in order. |
| `group` | An `AutoSizeGroup` to synchronize font sizes across multiple widgets. |
| `wrapWords` | Whether a single word that exceeds `maxWidth` may wrap across lines (default `true`). |
| `overflowReplacement` | Widget shown if the text still does not fit at `minFontSize`. |
| `textScaler` | Custom `TextScaler` (takes priority over `textScaleFactor` and `MediaQuery.textScalerOf`). |
| `textScaleFactor` | `@Deprecated` compatibility parameter mapped to `TextScaler.linear`. |
| `maxLines` | Maximum number of lines (falls back to `DefaultTextStyle.maxLines`). |
| `textKey`, `strutStyle`, `textAlign`, `textDirection`, `locale`, `softWrap`, `overflow`, `semanticsLabel`, `selectionColor` | Passed through to the underlying `Text` widget. |

### Groups (`AutoSizeGroup`)

Share one `AutoSizeGroup` instance across multiple `AutoSizeText` widgets so they all render at the smallest font size required by any member:

```dart
final group = AutoSizeGroup();

Row(
  children: [
    Expanded(child: AutoSizeText('OK', group: group, maxLines: 1)),
    Expanded(child: AutoSizeText('Confirm Order', group: group, maxLines: 1)),
  ],
);
```

### Overflow replacement

Display a fallback widget when text cannot fit even at `minFontSize`:

```dart
const AutoSizeText(
  'Very long text...',
  minFontSize: 14,
  maxLines: 1,
  overflowReplacement: Text('Too long'),
);
```

### Rich text

Use `AutoSizeText.rich` with `TextSpan` trees; child spans with explicit `fontSize` scale proportionally:

```dart
const AutoSizeText.rich(
  TextSpan(
    text: 'Sale: ',
    children: [
      TextSpan(text: '50% OFF', style: TextStyle(fontSize: 36)),
    ],
  ),
  style: TextStyle(fontSize: 20),
  maxLines: 1,
);
```

## Migration from `auto_size_text`

See [MIGRATION.md](MIGRATION.md) for a step-by-step guide.

## Credits

Inspired by and API-compatible with [`auto_size_text`](https://pub.dev/packages/auto_size_text) by Simon Leier.
