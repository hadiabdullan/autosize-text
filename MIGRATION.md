# Migrating from `auto_size_text`

`auto_size_text_next` is designed as a drop-in replacement for `auto_size_text` 3.0.0.

## 1. Update `pubspec.yaml`

```diff
 dependencies:
-  auto_size_text: ^3.0.0
+  auto_size_text_next: ^0.1.0
```

## 2. Update imports

```diff
-import 'package:auto_size_text/auto_size_text.dart';
+import 'package:auto_size_text_next/auto_size_text_next.dart';
```

Class names (`AutoSizeText`, `AutoSizeText.rich`, `AutoSizeGroup`) and parameter names remain identical.

## 3. Behavioural differences

1. **`textScaleFactor` is deprecated:** `textScaleFactor` still works for backwards compatibility (mapped to `TextScaler.linear`), but you should migrate to `textScaler` for full nonlinear accessibility scaling support.
2. **Unbounded constraints:** Instead of throwing an `Infinity or NaN toInt` error when placed inside an unconstrained `Row` or `ListView` without `maxLines`, `autosize_text` safely renders at the effective maximum font size.
3. **`selectionColor`:** Added pass-through support for `Text.selectionColor`.
