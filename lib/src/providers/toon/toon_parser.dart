import '../../errors.dart';
import '../../util/string_escape.dart';

class ToonParser {
  ToonParser(this.source, {this.indent = 2});

  final String source;
  final int indent;

  late final List<_Line> _lines;
  int _i = 0;

  Object? parse() {
    _lines = _tokenizeLines();
    if (_lines.isEmpty) {
      return <String, Object?>{};
    }

    final first = _lines.first.content;
    if (!_looksStructured(first) && _lines.length == 1) {
      return _parsePrimitive(first, _lines.first);
    }

    if (first.startsWith('[') && first.endsWith(':')) {
      return _parseArrayHeaderWithItems(
        null,
        _lines.first,
        0,
        alreadyConsumed: false,
      );
    }

    return _parseObject(0);
  }

  Map<String, Object?> _parseObject(int level) {
    final out = <String, Object?>{};
    while (_i < _lines.length) {
      final line = _lines[_i];
      if (line.level < level) {
        break;
      }
      if (line.level > level) {
        throw _fmt(line, 'unexpected indentation');
      }
      if (line.content.startsWith('-')) {
        break;
      }

      final colon = _findTopLevelColon(line.content);
      if (colon < 0) {
        throw _fmt(line, 'expected key:value');
      }

      final left = line.content.substring(0, colon).trim();
      final right = line.content.substring(colon + 1).trim();
      final header = _parseHeaderLeft(left, line);
      _i++;

      if (header.arrayLength != null) {
        out[header.key] = _parseArrayBody(header, right, line, level);
        continue;
      }

      if (right.isNotEmpty) {
        out[header.key] = _parsePrimitive(right, line);
      } else {
        if (_i >= _lines.length || _lines[_i].level <= level) {
          out[header.key] = <String, Object?>{};
        } else {
          out[header.key] = _parseObject(level + 1);
        }
      }
    }
    return out;
  }

  List<Object?> _parseArrayBody(
      _Header header, String right, _Line line, int parentLevel) {
    if (header.fields != null) {
      if (right.isNotEmpty) {
        throw _fmt(line, 'tabular arrays must use multiline rows');
      }
      final rows = <Object?>[];
      while (_i < _lines.length && _lines[_i].level == parentLevel + 1) {
        final rowLine = _lines[_i++];
        final values = _splitDelimited(rowLine.content)
            .map((t) => _parsePrimitive(t, rowLine))
            .toList();
        if (values.length != header.fields!.length) {
          throw _fmt(rowLine, 'tabular row length mismatch');
        }
        final row = <String, Object?>{};
        for (var j = 0; j < header.fields!.length; j++) {
          row[header.fields![j]] = values[j];
        }
        rows.add(row);
      }
      return rows;
    }

    if (right.isNotEmpty) {
      return _splitDelimited(right)
          .map((t) => _parsePrimitive(t, line))
          .toList();
    }

    return _parseArrayItems(parentLevel + 1);
  }

  List<Object?> _parseArrayItems(int level) {
    final out = <Object?>[];
    while (_i < _lines.length) {
      final line = _lines[_i];
      if (line.level < level) {
        break;
      }
      if (line.level != level || !line.content.startsWith('-')) {
        throw _fmt(line, 'expected list item');
      }

      final rest = line.content.substring(1).trimLeft();
      _i++;
      if (rest.isEmpty) {
        if (_i >= _lines.length || _lines[_i].level <= level) {
          out.add(<String, Object?>{});
          continue;
        }
        if (_lines[_i].content.startsWith('-')) {
          out.add(_parseArrayItems(level + 1));
        } else {
          out.add(_parseObject(level + 1));
        }
        continue;
      }

      if (rest.startsWith('[') && rest.endsWith(':')) {
        out.add(_parseArrayHeaderWithItems(
          null,
          line.copyWith(content: rest),
          level,
          alreadyConsumed: true,
        ));
        continue;
      }

      out.add(_parsePrimitive(rest, line));
    }
    return out;
  }

  List<Object?> _parseArrayHeaderWithItems(
    String? key,
    _Line line,
    int parentLevel, {
    required bool alreadyConsumed,
  }) {
    if (!alreadyConsumed) {
      _i++;
    }
    final header = _parseHeaderLeft(
      line.content.substring(0, line.content.length - 1),
      line,
      keyOverride: key,
    );
    return _parseArrayBody(header, '', line, parentLevel);
  }

  bool _looksStructured(String s) => s.contains(':') || s.startsWith('[');

  _Header _parseHeaderLeft(String left, _Line line, {String? keyOverride}) {
    final bracket = left.indexOf('[');
    if (bracket < 0) {
      return _Header(key: keyOverride ?? _parseKey(left, line));
    }

    final close = left.indexOf(']', bracket);
    if (close < 0) {
      throw _fmt(line, 'missing ] in array header');
    }

    final key = keyOverride ?? _parseKey(left.substring(0, bracket), line);
    final lenText = left.substring(bracket + 1, close).trim();
    final length = int.tryParse(lenText);
    if (length == null) {
      throw _fmt(line, 'invalid array length: $lenText');
    }

    List<String>? fields;
    final braceStart = left.indexOf('{', close + 1);
    if (braceStart >= 0) {
      final braceEnd = left.indexOf('}', braceStart + 1);
      if (braceEnd < 0) {
        throw _fmt(line, 'missing } in tabular header');
      }
      final body = left.substring(braceStart + 1, braceEnd).trim();
      fields = body.isEmpty
          ? <String>[]
          : _splitDelimited(body).map((k) => _parseKey(k, line)).toList();
    }

    return _Header(key: key, arrayLength: length, fields: fields);
  }

  String _parseKey(String raw, _Line line) {
    final text = raw.trim();
    if (text.startsWith('"') && text.endsWith('"') && text.length >= 2) {
      return unescapeJsonString(
        text.substring(1, text.length - 1),
        provider: 'toon',
        line: line.line,
        column: 1,
        snippet: line.content,
      );
    }
    return text;
  }

  Object? _parsePrimitive(String token, _Line line) {
    final t = token.trim();
    if (t == 'null') {
      return null;
    }
    if (t == 'true') {
      return true;
    }
    if (t == 'false') {
      return false;
    }
    if (t.startsWith('"') && t.endsWith('"') && t.length >= 2) {
      return unescapeJsonString(
        t.substring(1, t.length - 1),
        provider: 'toon',
        line: line.line,
        column: 1,
        snippet: line.content,
      );
    }
    final n = num.tryParse(t);
    if (n != null) {
      return n;
    }
    return t;
  }

  List<String> _splitDelimited(String input) {
    final values = <String>[];
    final b = StringBuffer();
    var inQuotes = false;
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (ch == '"' && (i == 0 || input[i - 1] != r'\')) {
        inQuotes = !inQuotes;
      }
      if (ch == ',' && !inQuotes) {
        values.add(b.toString().trim());
        b.clear();
        continue;
      }
      b.write(ch);
    }
    if (b.isNotEmpty || values.isNotEmpty) {
      values.add(b.toString().trim());
    }
    return values;
  }

  int _findTopLevelColon(String s) {
    var inQuotes = false;
    for (var i = 0; i < s.length; i++) {
      final ch = s[i];
      if (ch == '"' && (i == 0 || s[i - 1] != r'\')) {
        inQuotes = !inQuotes;
      } else if (ch == ':' && !inQuotes) {
        return i;
      }
    }
    return -1;
  }

  List<_Line> _tokenizeLines() {
    final out = <_Line>[];
    final raw = source.split('\n');
    for (var i = 0; i < raw.length; i++) {
      final lineNum = i + 1;
      final line = raw[i].replaceAll('\r', '');
      if (line.trim().isEmpty) {
        continue;
      }
      final spaces = line.length - line.trimLeft().length;
      if (spaces % indent != 0) {
        throw TokenPackFormatException(
          provider: 'toon',
          line: lineNum,
          column: 1,
          snippet: line,
          message: 'invalid indentation',
        );
      }
      out.add(_Line(
          line: lineNum, level: spaces ~/ indent, content: line.trimLeft()));
    }
    return out;
  }

  TokenPackFormatException _fmt(_Line line, String message) {
    return TokenPackFormatException(
      provider: 'toon',
      line: line.line,
      column: 1,
      snippet: line.content,
      message: message,
    );
  }
}

class _Header {
  _Header({required this.key, this.arrayLength, this.fields});

  final String key;
  final int? arrayLength;
  final List<String>? fields;
}

class _Line {
  _Line({required this.line, required this.level, required this.content});

  final int line;
  final int level;
  final String content;

  _Line copyWith({int? line, int? level, String? content}) {
    return _Line(
      line: line ?? this.line,
      level: level ?? this.level,
      content: content ?? this.content,
    );
  }
}
