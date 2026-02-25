import 'dart:convert';

import 'api.dart';
import 'options.dart';
import 'providers/ison/ison_model.dart';
import 'providers/ison_json/ison_json_provider.dart';
import 'providers/toon/toon_provider.dart';

class AutoPackResult {
  const AutoPackResult({
    required this.inputKind,
    required this.provider,
    required this.output,
    required this.inputLength,
    required this.outputLength,
  });

  final String inputKind;
  final String provider;
  final String output;
  final int inputLength;
  final int outputLength;

  double get ratioOfOriginal =>
      inputLength == 0 ? 0 : outputLength * 100 / inputLength;
}

AutoPackResult autoPack(
  String input, {
  TokenPackOptions options = const TokenPackOptions(),
}) {
  final inputLength = input.length;

  final jsonValue = _tryParseJson(input);
  if (jsonValue != null) {
    final toon =
        encodeJson(jsonValue, provider: ToonProvider(), options: options);
    final isonJson =
        encodeJson(jsonValue, provider: IsonJsonProvider(), options: options);

    if (toon.length <= isonJson.length) {
      return AutoPackResult(
        inputKind: 'json',
        provider: 'toon',
        output: toon,
        inputLength: inputLength,
        outputLength: toon.length,
      );
    }
    return AutoPackResult(
      inputKind: 'json',
      provider: 'ison_json',
      output: isonJson,
      inputLength: inputLength,
      outputLength: isonJson.length,
    );
  }

  final isonDoc = _tryParseIson(input);
  if (isonDoc != null) {
    final out = dumpIsonDocument(isonDoc);
    return AutoPackResult(
      inputKind: 'ison_document',
      provider: 'ison',
      output: out,
      inputLength: inputLength,
      outputLength: out.length,
    );
  }

  return AutoPackResult(
    inputKind: 'raw',
    provider: 'raw',
    output: input,
    inputLength: inputLength,
    outputLength: inputLength,
  );
}

Object? _tryParseJson(String input) {
  try {
    return jsonDecode(input);
  } catch (_) {
    return null;
  }
}

IsonDocument? _tryParseIson(String input) {
  try {
    return parseIsonDocument(input);
  } catch (_) {
    return null;
  }
}
