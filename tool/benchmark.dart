import 'package:token_pack/token_pack.dart';

void main() {
  final options = const TokenPackOptions();
  final cases = <String, Object?>{
    'chat_messages': {
      'messages': [
        {'role': 'system', 'content': 'You are helpful.'},
        {'role': 'user', 'content': 'Plan a 3-day trip.'},
        {'role': 'assistant', 'content': 'Sure, here is an itinerary.'},
      ],
    },
    'openapi_like': {
      'openapi': '3.0.0',
      'paths': {
        '/v1/chat/completions': {
          'post': {
            'requestBody': {
              'content': {
                'application/json': {
                  'schema': {
                    'type': 'object',
                    'properties': {
                      'model': {'type': 'string'},
                      'messages': {'type': 'array'},
                    },
                  },
                },
              },
            },
          },
        },
      },
    },
  };

  for (final entry in cases.entries) {
    final jsonLen = encodeStdJson(entry.value, options: options).length;
    final toonLen =
        encodeJson(entry.value, provider: ToonProvider(), options: options)
            .length;
    print('case=${entry.key} json=$jsonLen toon=$toonLen');
  }

  final isonDoc = isonDocumentFromJsonTables({
    'users': [
      {'id': 1, 'name': 'Alice', 'active': true},
      {'id': 2, 'name': 'Bob', 'active': false},
    ],
  });
  final isonText = dumpIsonDocument(isonDoc);
  print('case=ison_document chars=${isonText.length}');
}
