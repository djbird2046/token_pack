import 'package:test/test.dart';
import 'package:token_pack/token_pack.dart';

void main() {
  test('autoPack chooses best provider for JSON string', () {
    const input =
        '{"messages":[{"role":"user","content":"hello"},{"role":"assistant","content":"hi"}],"meta":{"lang":"zh-CN"}}';

    final r = autoPack(input);
    expect(r.inputKind, 'json');
    expect(r.provider == 'toon' || r.provider == 'ison_json', isTrue);
    expect(r.outputLength <= r.inputLength, isTrue);
  });

  test('autoPack routes ISON document to official ison path', () {
    const ison = '''
table.users
id name active
1 Alice true
2 Bob false
''';

    final r = autoPack(ison);
    expect(r.inputKind, 'ison_document');
    expect(r.provider, 'ison');
    expect(r.output.contains('table.users'), isTrue);
  });

  test('autoPack keeps unknown raw string', () {
    const raw = 'not-json and not-ison';
    final r = autoPack(raw);
    expect(r.inputKind, 'raw');
    expect(r.provider, 'raw');
    expect(r.output, raw);
  });
}
