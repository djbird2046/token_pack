import '../options.dart';

abstract class TokenPackProvider {
  String get name;

  String encode(
    Object? value, {
    TokenPackOptions options = const TokenPackOptions(),
  });

  Object? decode(
    String source, {
    TokenPackOptions options = const TokenPackOptions(),
  });
}
