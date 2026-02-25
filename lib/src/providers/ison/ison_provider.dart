// Reference baseline:
// - ISON: https://github.com/ISON-format/ison

import '../../errors.dart';
import '../../options.dart';
import '../provider.dart';
import 'ison_model.dart';
import 'ison_parser.dart';
import 'ison_writer.dart';

class IsonProvider implements TokenPackProvider {
  @override
  String get name => 'ison';

  @override
  Object? decode(
    String source, {
    TokenPackOptions options = const TokenPackOptions(),
  }) {
    return IsonParser(source).parse();
  }

  @override
  String encode(
    Object? value, {
    TokenPackOptions options = const TokenPackOptions(),
  }) {
    if (value is IsonDocument) {
      return IsonWriter().write(value, alignColumns: options.pretty);
    }
    if (value is Map<String, Object?>) {
      final doc = isonDocumentFromDict(value);
      return IsonWriter().write(doc, alignColumns: options.pretty);
    }
    throw TokenPackException(
        'IsonProvider.encode expects IsonDocument or Map<String, List<Map>>');
  }
}
