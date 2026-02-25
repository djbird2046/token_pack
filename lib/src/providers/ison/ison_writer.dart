import '../../util/num_codec.dart';
import '../../util/string_escape.dart';
import 'ison_model.dart';

class IsonWriter {
  String write(IsonDocument doc,
      {bool alignColumns = false, String delimiter = ' '}) {
    final lines = <String>[];

    for (var bi = 0; bi < doc.blocks.length; bi++) {
      final block = doc.blocks[bi];
      lines.add('${block.kind}.${block.name}');

      final fields = block.fieldInfo
          .map((f) => f.type == null ? f.name : '${f.name}:${f.type}')
          .join(delimiter);
      lines.add(fields);

      final widths = alignColumns ? _columnWidths(block) : <int>[];
      for (final row in block.rows) {
        lines.add(_rowText(row, block, delimiter, widths));
      }
      if (block.summaryRows.isNotEmpty) {
        lines.add('---');
        for (final row in block.summaryRows) {
          lines.add(_rowText(row, block, delimiter, widths));
        }
      }

      if (bi != doc.blocks.length - 1) {
        lines.add('');
      }
    }

    return lines.join('\n');
  }

  List<int> _columnWidths(IsonBlock block) {
    final widths = block.fields.map((f) => f.length).toList();
    for (final row in [...block.rows, ...block.summaryRows]) {
      for (var i = 0; i < block.fields.length; i++) {
        final s = _encodeValue(row[block.fields[i]]);
        if (s.length > widths[i]) {
          widths[i] = s.length;
        }
      }
    }
    return widths;
  }

  String _rowText(Map<String, Object?> row, IsonBlock block, String delimiter,
      List<int> widths) {
    final parts = <String>[];
    for (var i = 0; i < block.fields.length; i++) {
      var text = _encodeValue(row[block.fields[i]]);
      if (widths.isNotEmpty && i < block.fields.length - 1) {
        text = text.padRight(widths[i]);
      }
      parts.add(text);
    }
    return parts.join(delimiter);
  }

  String _encodeValue(Object? value) {
    if (value == null) {
      return 'null';
    }
    if (value is bool) {
      return value ? 'true' : 'false';
    }
    if (value is num) {
      return encodeJsonNum(value, strict: true);
    }
    if (value is IsonReference) {
      return value.toIson();
    }
    final s = value.toString();
    if (_needsQuote(s)) {
      return '"${escapeJsonString(s)}"';
    }
    return s;
  }

  bool _needsQuote(String s) {
    if (s.isEmpty ||
        s.contains(' ') ||
        s.contains('\t') ||
        s.contains('\n') ||
        s.contains('"') ||
        s.contains('\\')) {
      return true;
    }
    if (s == 'true' || s == 'false' || s == 'null' || s.startsWith(':')) {
      return true;
    }
    if (RegExp(r'^-?\d+(\.\d+)?$').hasMatch(s)) {
      return true;
    }
    return false;
  }
}
