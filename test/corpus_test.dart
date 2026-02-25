import 'package:test/test.dart';
import 'package:token_pack/token_pack.dart';

void main() {
  test('toon corpus roundtrip json', () {
    final payloads = <String, Object?>{
      'tool_call_args': {
        'tool': 'get_stock_price',
        'args': {'symbol': 'AAPL', 'period': '1d', 'includePrePost': false},
      },
      'chat_messages': {
        'messages': [
          {'role': 'system', 'content': 'You are concise.'},
          {'role': 'user', 'content': 'Summarize this codebase.'},
          {'role': 'assistant', 'content': 'Here is a concise summary.'},
        ],
      },
    };

    for (final entry in payloads.entries) {
      final encoded = encodeJson(entry.value, provider: ToonProvider());
      final decoded = decodeJson(encoded, provider: ToonProvider());
      expect(deepEqualJson(decoded, entry.value), isTrue, reason: entry.key);
    }
  });

  test('ison corpus parse/dump document', () {
    const text = '''
table.users
id:int name:string active:bool
1 Alice true
2 Bob false

table.orders
id user_id total
O1 :1 99.5
O2 :2 149.9
''';

    final doc = parseIsonDocument(text);
    final out = dumpIsonDocument(doc);
    final back = parseIsonDocument(out);
    expect(back.blocks.length, doc.blocks.length);
    expect(back.getBlock('users')?.rows.length, 2);
    expect(back.getBlock('orders')?.rows.length, 2);
  });
}
