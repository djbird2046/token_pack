import '../errors.dart';

String encodeJsonNum(num value, {required bool strict}) {
  if (strict && value is double && !value.isFinite) {
    throw TokenPackException('strictJson forbids non-finite numbers: $value');
  }
  return value.toString();
}

num decodeJsonNum(
  String text, {
  required String provider,
  required int line,
  required int column,
  required String snippet,
}) {
  try {
    return num.parse(text);
  } catch (_) {
    throw TokenPackFormatException(
      provider: provider,
      line: line,
      column: column,
      snippet: snippet,
      message: 'invalid number: $text',
    );
  }
}
