# Design Decisions

This document records implementation decisions made while building `autosize_text` where the spec left room for choice or edge-case interpretation.

1. **Workspace root:** Scaffolded the package directly in the repository root (`/Users/hadi/Projects/autosize-text`) rather than a nested `autosize_text/` subdirectory.
2. **Pure clean-room implementation:** Implemented `FontSizeSolver`, `AutoSizeText`, and `AutoSizeGroup` from scratch based on the public API specification of `auto_size_text` 3.0.0 without copying source code from `leisim/auto_size_text`.
3. **Font size step calculation:** Binary search operates on integer indices `0..N` where `N = ((maxFontSize - minFontSize) / stepGranularity).floor()` and `size(i) = minFontSize + i * stepGranularity` (rounded to avoid floating-point drift if needed, clamped to `maxFontSize`).
4. **Effective `maxFontSize`:** When `style?.fontSize` is null, `DefaultTextStyle.of(context).style.fontSize` is used; if that is also null, `14.0` is used as Flutter's default font size. `effectiveMaxFontSize = min(widget.maxFontSize, baseFontSize)`.
5. **Multiple of `stepGranularity` assertion:** Uses a floating-point tolerance (`1e-9`) when checking `(value / stepGranularity)` is an integer so values like `12.0` with `stepGranularity: 0.1` do not fail due to IEEE-754 representation.
6. **Group synchronization:** `AutoSizeGroup` notifies other members via `SchedulerBinding.instance.addPostFrameCallback` when the scheduler phase is `persistentCallbacks` or `midFrameMicrotasks`, or `scheduleMicrotask` otherwise, and always checks `mounted` before calling `setState`.
