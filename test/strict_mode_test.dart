import 'package:test/test.dart';
import 'package:token_pack/token_pack.dart';

void main() {
  test('strictJson rejects NaN and Infinity (TOON path)', () {
    expect(
      () => encodeJson(double.nan, provider: ToonProvider()),
      throwsA(isA<TokenPackException>()),
    );
    expect(
      () => encodeJson(double.infinity, provider: ToonProvider()),
      throwsA(isA<TokenPackException>()),
    );
  });

  test('strictJson rejects non-string keys', () {
    expect(
      () => encodeJson({1: 'v'}, provider: ToonProvider()),
      throwsA(isA<TokenPackException>()),
    );
  });

  test('toon parser syntax error throws TokenPackFormatException', () {
    expect(
      () => decodeJson('a: 1\n  b: 2', provider: ToonProvider()),
      throwsA(isA<TokenPackFormatException>()),
    );
  });

  test('ison parser syntax error throws TokenPackFormatException', () {
    expect(
      () => parseIsonDocument('table.users\nid name\n1 "unterminated'),
      throwsA(isA<TokenPackFormatException>()),
    );
  });
}
