# Examples

Run:

```bash
dart run example/basic_usage.dart
dart run example/length_compare.dart
dart run example/auto_pack.dart
```

What you will see:
- `basic_usage.dart`: original JSON + TOON encode/decode + ISON document demo
- `length_compare.dart`: JSON baseline vs TOON ratio + ISON document length
- `auto_pack.dart`: automatic routing (`json` => toon/ison_json choose shorter, `ison_document` => ison, otherwise raw)
