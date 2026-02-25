class TokenPackOptions {
  const TokenPackOptions({
    this.pretty = false,
    this.strictJson = true,
    this.indent = '  ',
    this.enableFolding = true,
    this.maxInlineLength = 80,
    this.stableKeyOrder = true,
  });

  final bool pretty;
  final bool strictJson;
  final String indent;
  final bool enableFolding;
  final int maxInlineLength;
  final bool stableKeyOrder;

  TokenPackOptions copyWith({
    bool? pretty,
    bool? strictJson,
    String? indent,
    bool? enableFolding,
    int? maxInlineLength,
    bool? stableKeyOrder,
  }) {
    return TokenPackOptions(
      pretty: pretty ?? this.pretty,
      strictJson: strictJson ?? this.strictJson,
      indent: indent ?? this.indent,
      enableFolding: enableFolding ?? this.enableFolding,
      maxInlineLength: maxInlineLength ?? this.maxInlineLength,
      stableKeyOrder: stableKeyOrder ?? this.stableKeyOrder,
    );
  }
}
