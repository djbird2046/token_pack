import 'dart:convert';

import 'json/json_model.dart';
import 'options.dart';
import 'providers/ison/ison_model.dart';
import 'providers/ison/ison_provider.dart';
import 'providers/provider.dart';
import 'providers/toon/toon_provider.dart';

String encodeJson(
  Object? value, {
  TokenPackProvider? provider,
  TokenPackOptions options = const TokenPackOptions(),
}) {
  final normalized = normalizeJsonValue(value, options);
  final selected = provider ?? ToonProvider();
  return selected.encode(normalized, options: options);
}

Object? decodeJson(
  String source, {
  TokenPackProvider? provider,
  TokenPackOptions options = const TokenPackOptions(),
}) {
  final selected = provider ?? ToonProvider();
  final decoded = selected.decode(source, options: options);
  return normalizeJsonValue(decoded, options);
}

String encodeStdJson(
  Object? value, {
  TokenPackOptions options = const TokenPackOptions(),
}) {
  final normalized = normalizeJsonValue(value, options);
  return jsonEncode(normalized);
}

IsonDocument parseIsonDocument(String source) {
  final decoded = IsonProvider().decode(source);
  return decoded as IsonDocument;
}

String dumpIsonDocument(IsonDocument document, {bool alignColumns = false}) {
  return IsonProvider().encode(
    document,
    options: TokenPackOptions(pretty: alignColumns),
  );
}

IsonDocument isonDocumentFromJsonTables(
  Map<String, Object?> data, {
  String kind = 'table',
}) {
  return isonDocumentFromDict(data, kind: kind);
}
