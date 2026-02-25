// Reference baseline:
// - TOON: https://github.com/toon-format/toon
// - TOON Spec: https://github.com/toon-format/spec

import '../../json/json_model.dart';
import '../../options.dart';
import '../provider.dart';
import 'toon_parser.dart';
import 'toon_writer.dart';

class ToonProvider implements TokenPackProvider {
  @override
  String get name => 'toon';

  @override
  Object? decode(
    String source, {
    TokenPackOptions options = const TokenPackOptions(),
  }) {
    final decoded = ToonParser(source, indent: options.indent.length).parse();
    return normalizeJsonValue(decoded, options);
  }

  @override
  String encode(
    Object? value, {
    TokenPackOptions options = const TokenPackOptions(),
  }) {
    final normalized = normalizeJsonValue(value, options);
    return ToonWriter(options).write(normalized);
  }
}
