import 'package:token_pack/token_pack.dart';

void main() {
  final payload = {
    'messages': [
      {'role': 'system', 'content': 'You are concise.'},
      {'role': 'user', 'content': 'Say hello'},
      {'role': 'assistant', 'content': 'hello'},
    ],
    'meta': {'lang': 'zh-CN', 'version': 1},
  };

  final toonText = encodeJson(payload, provider: ToonProvider());
  final jsonText = encodeStdJson(payload);
  final toonBack = decodeJson(toonText, provider: ToonProvider());

  final toonRatio = _sizeRatio(base: jsonText.length, packed: toonText.length);

  print('--- Original JSON ---');
  print('json_len=${jsonText.length}');
  print('$jsonText\n');

  print('--- Provider: TOON ---');
  print(
      'json_len=${jsonText.length} packed_len=${toonText.length} ratio_of_original=${toonRatio.toStringAsFixed(2)}%');
  print(toonText);
  print('roundtrip ok: ${deepEqualJson(payload, toonBack)}');

  final isonDoc = isonDocumentFromJsonTables({
    'users': [
      {'id': 1, 'name': 'Alice', 'active': true},
      {'id': 2, 'name': 'Bob', 'active': false},
    ],
  });
  final isonText = dumpIsonDocument(isonDoc);
  final parsed = parseIsonDocument(isonText);
  print('\n--- ISON Document ---');
  print(isonText);
  print('blocks: ${parsed.blocks.length}');
}

double _sizeRatio({required int base, required int packed}) {
  if (base == 0) {
    return 0;
  }
  return packed * 100 / base;
}
