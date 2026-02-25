import '../../errors.dart';
import '../../options.dart';
import '../../util/num_codec.dart';
import '../../util/string_escape.dart';

class ToonWriter {
  ToonWriter(this.options);

  final TokenPackOptions options;

  String write(Object? value) {
    final lines = <String>[];
    _writeRoot(value, 0, lines);
    return lines.join('\n');
  }

  void _writeRoot(Object? value, int depth, List<String> out) {
    if (_isPrimitive(value)) {
      out.add(_encodePrimitive(value));
      return;
    }
    if (value is Map<String, Object?>) {
      _writeObject(value, depth, out);
      return;
    }
    if (value is List) {
      out.add('${_indent(depth)}[${value.length}]:');
      _writeArrayItems(value, depth + 1, out);
      return;
    }
    throw TokenPackException(
        'unsupported TOON root type: ${value.runtimeType}');
  }

  void _writeObject(Map<String, Object?> map, int depth, List<String> out) {
    final entries = map.entries.toList();
    if (options.stableKeyOrder) {
      entries.sort((a, b) => a.key.compareTo(b.key));
    }

    for (final entry in entries) {
      final key = _encodeKey(entry.key);
      final value = entry.value;
      if (_isPrimitive(value)) {
        out.add('${_indent(depth)}$key: ${_encodePrimitive(value)}');
      } else if (value is Map<String, Object?>) {
        out.add('${_indent(depth)}$key:');
        _writeObject(value, depth + 1, out);
      } else if (value is List) {
        _writeArrayWithKey(key, value, depth, out);
      } else {
        throw TokenPackException(
            'unsupported TOON value type: ${value.runtimeType}');
      }
    }
  }

  void _writeArrayWithKey(
      String key, List<dynamic> list, int depth, List<String> out) {
    if (_isPrimitiveArray(list)) {
      out.add(
          '${_indent(depth)}$key[${list.length}]: ${list.map(_encodePrimitive).join(',')}');
      return;
    }

    final header = _extractTabularHeader(list);
    if (header != null) {
      final fields = header.map(_encodeKey).join(',');
      out.add('${_indent(depth)}$key[${list.length}]{$fields}:');
      for (final raw in list.cast<Map<String, Object?>>()) {
        final row = header.map((k) => _encodePrimitive(raw[k])).join(',');
        out.add('${_indent(depth + 1)}$row');
      }
      return;
    }

    out.add('${_indent(depth)}$key[${list.length}]:');
    _writeArrayItems(list, depth + 1, out);
  }

  void _writeArrayItems(List<dynamic> list, int depth, List<String> out) {
    for (final item in list) {
      if (_isPrimitive(item)) {
        out.add('${_indent(depth)}- ${_encodePrimitive(item)}');
      } else if (item is Map<String, Object?>) {
        out.add('${_indent(depth)}-');
        _writeObject(item, depth + 1, out);
      } else if (item is List) {
        if (_isPrimitiveArray(item)) {
          out.add(
              '${_indent(depth)}- [${item.length}]: ${item.map(_encodePrimitive).join(',')}');
        } else {
          out.add('${_indent(depth)}- [${item.length}]:');
          _writeArrayItems(item, depth + 1, out);
        }
      } else {
        throw TokenPackException(
            'unsupported TOON array item type: ${item.runtimeType}');
      }
    }
  }

  List<String>? _extractTabularHeader(List<dynamic> list) {
    if (!options.enableFolding ||
        list.isEmpty ||
        list.any((e) => e is! Map<String, Object?>)) {
      return null;
    }
    final first = list.first as Map<String, Object?>;
    if (first.isEmpty) {
      return null;
    }
    final header = first.keys.toList();

    for (final row in list.cast<Map<String, Object?>>()) {
      if (row.length != header.length) {
        return null;
      }
      for (final key in header) {
        if (!row.containsKey(key) || !_isPrimitive(row[key])) {
          return null;
        }
      }
    }
    return header;
  }

  bool _isPrimitiveArray(List<dynamic> list) => list.every(_isPrimitive);

  bool _isPrimitive(Object? value) =>
      value == null || value is bool || value is num || value is String;

  String _encodePrimitive(Object? value) {
    if (value == null) {
      return 'null';
    }
    if (value is bool) {
      return value ? 'true' : 'false';
    }
    if (value is num) {
      return encodeJsonNum(value, strict: options.strictJson);
    }
    if (value is String) {
      if (_needsQuote(value)) {
        return '"${escapeJsonString(value)}"';
      }
      return value;
    }
    throw TokenPackException('not a primitive: ${value.runtimeType}');
  }

  String _encodeKey(String key) {
    if (!_needsQuote(key)) {
      return key;
    }
    return '"${escapeJsonString(key)}"';
  }

  bool _needsQuote(String s) {
    if (s.isEmpty) {
      return true;
    }
    if (s == 'true' || s == 'false' || s == 'null') {
      return true;
    }
    final n = num.tryParse(s);
    if (n != null && n.toString() == s) {
      return true;
    }
    for (final code in s.codeUnits) {
      final isSafe = (code >= 48 && code <= 57) ||
          (code >= 65 && code <= 90) ||
          (code >= 97 && code <= 122) ||
          code == 95 ||
          code == 45;
      if (!isSafe) {
        return true;
      }
    }
    return false;
  }

  String _indent(int depth) => options.indent * depth;
}
