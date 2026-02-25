import 'package:test/test.dart';
import 'package:token_pack/token_pack.dart';

void main() {
  test('print benchmark style length report', () {
    final cases = <String, Object?>{
      'chat_messages': {
        'messages': [
          {'role': 'system', 'content': 'You are helpful.'},
          {'role': 'user', 'content': 'Plan a 3-day trip.'},
          {'role': 'assistant', 'content': 'Sure, here is an itinerary.'},
        ],
      },
      'tool_call_args': {
        'name': 'get_weather',
        'arguments': {
          'city': 'SF',
          'units': 'metric',
          'days': [1, 2, 3],
        },
      },
    };

    for (final entry in cases.entries) {
      final jsonLen = encodeStdJson(entry.value).length;
      final toonLen = encodeJson(entry.value, provider: ToonProvider()).length;
      print('case=${entry.key} json=$jsonLen toon=$toonLen');
      expect(toonLen > 0, isTrue);
    }

    final isonDoc = isonDocumentFromJsonTables({
      'users': [
        {'id': 1, 'name': 'Alice'},
        {'id': 2, 'name': 'Bob'},
      ]
    });
    final isonText = dumpIsonDocument(isonDoc);
    print('case=ison_table chars=${isonText.length}');
    expect(isonText.isNotEmpty, isTrue);
  });
}
