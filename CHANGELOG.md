## 0.1.0

- Initial release: API-compatible successor to `auto_size_text` 3.0.0.
- `TextScaler` support (including nonlinear scaling), with deprecated `textScaleFactor` mapped to `TextScaler.linear`.
- Fixed `TextPainter` leak by disposing every painter in a `finally` block.
- Fixed Infinity/NaN crash on unbounded or zero constraints.
- Full unit, widget, `TextScaler`, `AutoSizeGroup`, and `leak_tracker` test suite; WebAssembly (Wasm) ready.
