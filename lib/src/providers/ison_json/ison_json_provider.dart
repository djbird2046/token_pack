import '../../errors.dart';
import '../../json/json_model.dart';
import '../../options.dart';
import '../../util/num_codec.dart';
import '../../util/string_escape.dart';
import '../provider.dart';

/// JSON-oriented ISON subset provider (token-pack internal strategy for auto pack).
///
/// Reference baseline for naming/intent:
/// - https://github.com/ISON-format/ison
class IsonJsonProvider implements TokenPackProvider {
  @override
  String get name => 'ison_json';

  @override
  Object? decode(
    String source, {
    TokenPackOptions options = const TokenPackOptions(),
  }) {
    final parser = _Parser(source);
    final value = parser.parse();
    return normalizeJsonValue(value, options);
  }

  @override
  String encode(
    Object? value, {
    TokenPackOptions options = const TokenPackOptions(),
  }) {
    final normalized = normalizeJsonValue(value, options);
    return _Writer(options).write(normalized);
  }
}

class _Writer {
  _Writer(this.options);

  final TokenPackOptions options;

  String write(Object? value) => _writeValue(value);

  String _writeValue(Object? value) {
    if (value == null) return 'null';
    if (value is bool) return value ? 'true' : 'false';
    if (value is num) return encodeJsonNum(value, strict: options.strictJson);
    if (value is String) return '"${escapeJsonString(value)}"';

    if (value is List) {
      if (options.enableFolding && _canFold(value)) {
        return _writeFolded(value.cast<Map<String, Object?>>());
      }
      return '[${value.map(_writeValue).join(',')}]';
    }

    if (value is Map<String, Object?>) {
      final entries = value.entries.toList();
      if (options.stableKeyOrder) {
        entries.sort((a, b) => a.key.compareTo(b.key));
      }
      return '{${entries.map((e) => '"${escapeJsonString(e.key)}":${_writeValue(e.value)}').join(',')}}';
    }

    throw TokenPackException(
        'unsupported type in ison_json: ${value.runtimeType}');
  }

  bool _canFold(List<dynamic> list) {
    if (list.length < 2) return false;
    if (list.any((e) => e is! Map<String, Object?>)) return false;

    final first = (list.first as Map<String, Object?>).keys.toList();
    for (final row in list.skip(1).cast<Map<String, Object?>>()) {
      final keys = row.keys.toList();
      if (keys.length != first.length) return false;
      for (var i = 0; i < keys.length; i++) {
        if (keys[i] != first[i]) return false;
      }
    }
    return true;
  }

  String _writeFolded(List<Map<String, Object?>> rows) {
    final keys = rows.first.keys.toList();
    final head = keys.map((k) => '"${escapeJsonString(k)}"').join(',');
    final body = rows
        .map((row) => '[${keys.map((k) => _writeValue(row[k])).join(',')}]')
        .join(',');
    return '#[$head|$body]';
  }
}

class _Parser {
  _Parser(this.source);

  final String source;
  int i = 0;

  Object? parse() {
    _ws();
    final v = _value();
    _ws();
    if (!_eof()) {
      _err('unexpected trailing content');
    }
    return v;
  }

  Object? _value() {
    _ws();
    if (_eof()) _err('expected value');
    final c = source[i];

    if (c == '{') return _object();
    if (c == '[') return _array();
    if (c == '#') return _fold();
    if (c == '"') return _string();

    if (_startsWith('true')) {
      i += 4;
      return true;
    }
    if (_startsWith('false')) {
      i += 5;
      return false;
    }
    if (_startsWith('null')) {
      i += 4;
      return null;
    }

    return _number();
  }

  Map<String, Object?> _object() {
    _expect('{');
    _ws();
    final out = <String, Object?>{};
    if (_peek('}')) {
      i++;
      return out;
    }

    while (true) {
      final k = _string();
      _ws();
      _expect(':');
      final v = _value();
      out[k] = v;
      _ws();
      if (_peek('}')) {
        i++;
        return out;
      }
      _expect(',');
    }
  }

  List<Object?> _array() {
    _expect('[');
    _ws();
    final out = <Object?>[];
    if (_peek(']')) {
      i++;
      return out;
    }
    while (true) {
      out.add(_value());
      _ws();
      if (_peek(']')) {
        i++;
        return out;
      }
      _expect(',');
    }
  }

  List<Object?> _fold() {
    _expect('#');
    _expect('[');

    final headers = <String>[];
    while (true) {
      _ws();
      headers.add(_string());
      _ws();
      if (_peek('|')) {
        i++;
        break;
      }
      _expect(',');
    }

    final rows = <Object?>[];
    _ws();
    if (_peek(']')) {
      i++;
      return rows;
    }

    while (true) {
      final row = _array();
      if (row.length != headers.length) {
        _err('fold row length mismatch');
      }
      final obj = <String, Object?>{};
      for (var idx = 0; idx < headers.length; idx++) {
        obj[headers[idx]] = row[idx];
      }
      rows.add(obj);

      _ws();
      if (_peek(']')) {
        i++;
        return rows;
      }
      _expect(',');
    }
  }

  String _string() {
    _expect('"');
    final b = StringBuffer();
    var esc = false;
    while (!_eof()) {
      final c = source[i++];
      if (!esc && c == '"') {
        return unescapeJsonString(
          b.toString(),
          provider: 'ison_json',
          line: 1,
          column: i,
          snippet: _snippet(),
        );
      }
      if (!esc && c == r'\') {
        esc = true;
        b.write(c);
        continue;
      }
      esc = false;
      b.write(c);
    }
    _err('unterminated string');
  }

  num _number() {
    final start = i;
    if (_peek('-')) i++;
    while (!_eof() && _digit(source[i])) i++;
    if (!_eof() && source[i] == '.') {
      i++;
      while (!_eof() && _digit(source[i])) i++;
    }
    if (!_eof() && (source[i] == 'e' || source[i] == 'E')) {
      i++;
      if (!_eof() && (source[i] == '+' || source[i] == '-')) i++;
      while (!_eof() && _digit(source[i])) i++;
    }
    final text = source.substring(start, i);
    final n = num.tryParse(text);
    if (n == null) {
      _err('invalid number: $text');
    }
    return n;
  }

  bool _peek(String c) => !_eof() && source[i] == c;
  bool _eof() => i >= source.length;
  bool _startsWith(String s) => source.startsWith(s, i);
  bool _digit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

  void _expect(String c) {
    _ws();
    if (_eof() || source[i] != c) _err('expected "$c"');
    i++;
  }

  void _ws() {
    while (!_eof()) {
      final c = source[i];
      if (c == ' ' || c == '\n' || c == '\r' || c == '\t') {
        i++;
      } else {
        break;
      }
    }
  }

  String _snippet() {
    final s = (i - 10).clamp(0, source.length);
    final e = (i + 10).clamp(0, source.length);
    return source.substring(s, e);
  }

  Never _err(String msg) {
    throw TokenPackFormatException(
      provider: 'ison_json',
      line: 1,
      column: i + 1,
      snippet: _snippet(),
      message: msg,
    );
  }
}
