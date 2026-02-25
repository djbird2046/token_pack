import '../errors.dart';

String escapeJsonString(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    switch (rune) {
      case 0x08:
        buffer.write(r'\b');
      case 0x09:
        buffer.write(r'\t');
      case 0x0A:
        buffer.write(r'\n');
      case 0x0C:
        buffer.write(r'\f');
      case 0x0D:
        buffer.write(r'\r');
      case 0x22:
        buffer.write(r'\"');
      case 0x5C:
        buffer.write(r'\\');
      default:
        if (rune < 0x20) {
          buffer.write('\\u${rune.toRadixString(16).padLeft(4, '0')}');
        } else {
          buffer.write(String.fromCharCode(rune));
        }
    }
  }
  return buffer.toString();
}

String unescapeJsonString(
  String input, {
  required String provider,
  required int line,
  required int column,
  required String snippet,
}) {
  final out = StringBuffer();
  for (var i = 0; i < input.length; i++) {
    final ch = input[i];
    if (ch != r'\') {
      out.write(ch);
      continue;
    }
    if (i + 1 >= input.length) {
      throw TokenPackFormatException(
        provider: provider,
        line: line,
        column: column,
        snippet: snippet,
        message: 'dangling escape',
      );
    }
    i++;
    final e = input[i];
    switch (e) {
      case '"':
        out.write('"');
      case '\\':
        out.write('\\');
      case '/':
        out.write('/');
      case 'b':
        out.writeCharCode(0x08);
      case 'f':
        out.writeCharCode(0x0C);
      case 'n':
        out.writeCharCode(0x0A);
      case 'r':
        out.writeCharCode(0x0D);
      case 't':
        out.writeCharCode(0x09);
      case 'u':
        if (i + 4 >= input.length) {
          throw TokenPackFormatException(
            provider: provider,
            line: line,
            column: column,
            snippet: snippet,
            message: 'invalid unicode escape',
          );
        }
        final hex = input.substring(i + 1, i + 5);
        final value = int.tryParse(hex, radix: 16);
        if (value == null) {
          throw TokenPackFormatException(
            provider: provider,
            line: line,
            column: column,
            snippet: snippet,
            message: 'invalid unicode escape: $hex',
          );
        }
        out.writeCharCode(value);
        i += 4;
      default:
        throw TokenPackFormatException(
          provider: provider,
          line: line,
          column: column,
          snippet: snippet,
          message: 'unknown escape: \\$e',
        );
    }
  }
  return out.toString();
}
