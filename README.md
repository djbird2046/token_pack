# token_pack

[中文文档 (README-zh_CN)](./README-zh_CN.md)

`token_pack` is a provider-based Dart library with two separate format implementations:
- `ToonProvider`: TOON-style JSON-oriented indentation format
- `IsonProvider`: official ISON block/table document format

It also provides `autoPack(String)` to automatically choose a compact output strategy.

## Official references

- TOON official repo: <https://github.com/toon-format/toon>
- ISON official repo: <https://github.com/ISON-format/ison>
- TOON spec (optional): <https://github.com/toon-format/spec>

## Strategy

- JSON string input: try both `TOON` and `ISON-for-JSON` (`IsonJsonProvider`), pick the shorter output.
- ISON table/block input: parse and normalize with official `IsonProvider`.
- Other text: keep raw.

## Quick usage

```dart
import 'package:token_pack/token_pack.dart';

void main() {
  final input = '{"messages":[{"role":"user","content":"hello"}]}';

  final packed = autoPack(input);
  print(packed.inputKind); // json
  print(packed.provider);  // toon or ison_json
  print(packed.ratioOfOriginal);
  print(packed.output);
}
```

## Explicit provider usage

```dart
import 'package:token_pack/token_pack.dart';

void main() {
  final payload = {
    'messages': [
      {'role': 'user', 'content': 'hello'},
      {'role': 'assistant', 'content': 'hi'},
    ]
  };

  final toon = encodeJson(payload, provider: ToonProvider());
  final back = decodeJson(toon, provider: ToonProvider());

  final doc = isonDocumentFromJsonTables({
    'users': [
      {'id': 1, 'name': 'Alice'},
      {'id': 2, 'name': 'Bob'},
    ]
  });
  final isonText = dumpIsonDocument(doc);
  final parsed = parseIsonDocument(isonText);

  print(toon);
  print(back);
  print(isonText);
  print(parsed.blocks.length);
}
```

## Examples

```bash
dart run example/basic_usage.dart
dart run example/length_compare.dart
dart run example/auto_pack.dart
```

Differences between the three examples:
- `basic_usage.dart`: end-to-end usage and semantics demo (TOON JSON roundtrip + ISON document demo).
- `length_compare.dart`: size-oriented comparison output (`json_len`, `packed_len`, `ratio_of_original`).
- `auto_pack.dart`: automatic routing/selection demo (`json` -> `toon/ison_json`, `ison_document` -> `ison`, otherwise `raw`).
