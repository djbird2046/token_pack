import 'package:token_pack/token_pack.dart';

void main() {
  final payload = {
    'tools': [
      {
        'name': 'get_weather',
        'input': {'city': 'San Francisco', 'days': 3},
      },
      {
        'name': 'get_news',
        'input': {'topic': 'AI', 'topK': 5},
      },
      {
        'name': 'get_stock',
        'input': {'symbol': 'AAPL', 'window': '1d'},
      },
    ],
    'messages': [
      {'role': 'user', 'content': 'help me prepare a short daily brief'},
    ],
  };

  final jsonText = encodeStdJson(payload);
  final toonText = encodeJson(payload, provider: ToonProvider());

  print(
      'Provider=json json_len=${jsonText.length} packed_len=${jsonText.length} ratio_of_original=100.00%');
  print(jsonText);
  print('');
  print(
      'Provider=toon json_len=${jsonText.length} packed_len=${toonText.length} ratio_of_original=${_sizeRatio(base: jsonText.length, packed: toonText.length).toStringAsFixed(2)}%');
  print(toonText);

  final doc = isonDocumentFromJsonTables({
    'tools': [
      {'id': 1, 'name': 'get_weather'},
      {'id': 2, 'name': 'get_news'},
      {'id': 3, 'name': 'get_stock'},
    ],
  });
  final isonText = dumpIsonDocument(doc);
  print('');
  print('Provider=ison_document chars=${isonText.length}');
  print(isonText);
}

double _sizeRatio({required int base, required int packed}) {
  if (base == 0) {
    return 0;
  }
  return packed * 100 / base;
}
