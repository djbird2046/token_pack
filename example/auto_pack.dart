import 'package:token_pack/token_pack.dart';

void main() {
  const jsonInput = '{"messages":[{"role":"user","content":"hello"},{"role":"assistant","content":"hi"}],"meta":{"lang":"zh-CN"}}';

  const isonInput = '''
table.users
id name active
1 Alice true
2 Bob false
''';

  const rawInput = 'just some free text, not json, not ison block';

  _runCase('json', jsonInput);
  _runCase('ison_document', isonInput);
  _runCase('raw', rawInput);
}

void _runCase(String label, String input) {
  final result = autoPack(input);

  print('--- case=$label ---');
  print('input_kind=${result.inputKind}');
  print('provider=${result.provider}');
  print('input_len=${result.inputLength}');
  print('output_len=${result.outputLength}');
  print('ratio_of_original=${result.ratioOfOriginal.toStringAsFixed(2)}%');
  print('output:');
  print(result.output);
  print('');
}
