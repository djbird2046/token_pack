class TokenPackException implements Exception {
  TokenPackException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TokenPackFormatException extends TokenPackException {
  TokenPackFormatException({
    required String provider,
    required this.line,
    required this.column,
    required this.snippet,
    required String message,
  })  : provider = provider,
        super('[$provider:$line:$column] $message | near: "$snippet"');

  final String provider;
  final int line;
  final int column;
  final String snippet;
}

class UnsupportedFeatureError extends TokenPackFormatException {
  UnsupportedFeatureError({
    required String provider,
    required this.name,
    required int line,
    required int column,
    required String snippet,
    required this.hint,
  }) : super(
          provider: provider,
          line: line,
          column: column,
          snippet: snippet,
          message: 'unsupported feature: $name, hint: $hint',
        );

  final String name;
  final String hint;
}
