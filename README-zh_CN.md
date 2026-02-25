# token_pack

[English README](./README.md)

`token_pack` 是一个 provider 集合库，包含两套分离语义实现：
- `ToonProvider`：TOON 风格，面向 JSON 树
- `IsonProvider`：官方 ISON block/table 文档语义

同时提供 `autoPack(String)` 自动选择更省长度的输出。

## 官方参考

- TOON 官方仓库：<https://github.com/toon-format/toon>
- ISON 官方仓库：<https://github.com/ISON-format/ison>
- TOON spec（可选）：<https://github.com/toon-format/spec>

## 自动策略

- 输入是 JSON 字符串：同时尝试 `TOON` 和 `ISON-for-JSON`（`IsonJsonProvider`），选更短结果。
- 输入是 ISON 表格/块文档：走官方 `IsonProvider` 做解析与规范化输出。
- 其它文本：原样返回。

## 快速使用

```dart
import 'package:token_pack/token_pack.dart';

void main() {
  final input = '{"messages":[{"role":"user","content":"hello"}]}';

  final packed = autoPack(input);
  print(packed.inputKind); // json
  print(packed.provider);  // toon 或 ison_json
  print(packed.ratioOfOriginal);
  print(packed.output);
}
```

## 显式使用 provider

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

## 示例

```bash
dart run example/basic_usage.dart
dart run example/length_compare.dart
dart run example/auto_pack.dart
```

三个示例的区别：
- `basic_usage.dart`：端到端用法与语义演示（TOON 的 JSON roundtrip + ISON 文档示例）。
- `length_compare.dart`：侧重体积对比（`json_len`、`packed_len`、`ratio_of_original`）。
- `auto_pack.dart`：自动路由/自动选择演示（`json` -> `toon/ison_json`，`ison_document` -> `ison`，其它 -> `raw`）。
