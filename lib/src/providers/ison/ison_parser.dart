import '../../errors.dart';
import '../../util/string_escape.dart';
import 'ison_model.dart';

class IsonParser {
  IsonParser(this.source);

  final String source;

  IsonDocument parse() {
    final doc = IsonDocument();
    final lines = source.split('\n');
    var i = 0;

    while (i < lines.length) {
      final lineNo = i + 1;
      final line = lines[i].trim();
      if (line.isEmpty || line.startsWith('#')) {
        i++;
        continue;
      }

      final dot = line.indexOf('.');
      if (dot < 1 || dot == line.length - 1) {
        throw _fmt(lineNo, line, 'invalid block header, expected kind.name');
      }
      final kind = line.substring(0, dot).trim();
      final name = line.substring(dot + 1).trim();
      final block = IsonBlock(kind: kind, name: name);
      i++;

      while (i < lines.length &&
          (lines[i].trim().isEmpty || lines[i].trim().startsWith('#'))) {
        i++;
      }
      if (i >= lines.length) {
        doc.blocks.add(block);
        break;
      }

      final fieldsLine = lines[i].trim();
      if (fieldsLine.contains('.')) {
        doc.blocks.add(block);
        continue;
      }
      final fieldTokens = _tokenizeLine(fieldsLine);
      for (final token in fieldTokens) {
        final c = token.indexOf(':');
        if (c >= 0) {
          final field = token.substring(0, c);
          final type = token.substring(c + 1);
          block.fields.add(field);
          block.fieldInfo.add(IsonFieldInfo(
              name: field, type: type, isComputed: type == 'computed'));
        } else {
          block.fields.add(token);
          block.fieldInfo.add(IsonFieldInfo(name: token));
        }
      }
      i++;

      var inSummary = false;
      while (i < lines.length) {
        final raw = lines[i];
        final trimmed = raw.trim();
        if (trimmed.isEmpty) {
          i++;
          break;
        }
        if (trimmed.startsWith('#')) {
          i++;
          continue;
        }
        if (_looksLikeHeader(trimmed)) {
          break;
        }
        if (trimmed == '---') {
          inSummary = true;
          i++;
          continue;
        }

        final values = _tokenizeLine(trimmed);
        final row = <String, Object?>{};
        for (var col = 0;
            col < block.fields.length && col < values.length;
            col++) {
          row[block.fields[col]] = _parseValue(values[col], i + 1, trimmed);
        }
        if (inSummary) {
          block.summaryRows.add(row);
        } else {
          block.rows.add(row);
        }
        i++;
      }

      doc.blocks.add(block);
    }

    return doc;
  }

  bool _looksLikeHeader(String line) {
    final dot = line.indexOf('.');
    if (dot <= 0 || dot == line.length - 1) {
      return false;
    }
    return !line.contains(' ');
  }

  List<String> _tokenizeLine(String line) {
    final tokens = <String>[];
    final b = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '#' && !inQuotes) {
        break;
      }
      if (ch == '"' && (i == 0 || line[i - 1] != r'\')) {
        inQuotes = !inQuotes;
        b.write(ch);
        continue;
      }

      if (!inQuotes && (ch == ' ' || ch == '\t')) {
        if (b.isNotEmpty) {
          tokens.add(b.toString());
          b.clear();
        }
        continue;
      }
      b.write(ch);
    }

    if (b.isNotEmpty) {
      tokens.add(b.toString());
    }
    return tokens;
  }

  Object? _parseValue(String token, int line, String snippet) {
    if (token == 'null' || token == '~') {
      return null;
    }
    if (token == 'true') {
      return true;
    }
    if (token == 'false') {
      return false;
    }
    if (token.startsWith(':')) {
      final body = token.substring(1);
      final parts = body.split(':');
      if (parts.length == 1) {
        return IsonReference(parts[0]);
      }
      if (parts.length == 2) {
        return IsonReference(parts[1], type: parts[0]);
      }
      throw _fmt(line, snippet, 'invalid reference: $token');
    }

    final n = num.tryParse(token);
    if (n != null) {
      return n;
    }

    if (token.startsWith('"')) {
      if (!token.endsWith('"') || token.length < 2) {
        throw _fmt(line, snippet, 'unterminated quoted string');
      }
      return unescapeJsonString(
        token.substring(1, token.length - 1),
        provider: 'ison',
        line: line,
        column: 1,
        snippet: snippet,
      );
    }

    return token;
  }

  TokenPackFormatException _fmt(int line, String snippet, String message) {
    return TokenPackFormatException(
      provider: 'ison',
      line: line,
      column: 1,
      snippet: snippet,
      message: message,
    );
  }
}
