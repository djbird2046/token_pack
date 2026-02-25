import '../errors.dart';
import '../options.dart';

Object? normalizeJsonValue(Object? value, TokenPackOptions options) {
  if (value == null || value is bool || value is String) {
    return value;
  }
  if (value is num) {
    if (options.strictJson && value is double && !value.isFinite) {
      throw TokenPackException('strictJson forbids non-finite numbers: $value');
    }
    return value;
  }
  if (value is List) {
    return value.map((item) => normalizeJsonValue(item, options)).toList();
  }
  if (value is Map) {
    final out = <String, Object?>{};
    final entries = <MapEntry<String, Object?>>[];
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String && options.strictJson) {
        throw TokenPackException('strictJson forbids non-string map key: $key');
      }
      entries.add(MapEntry(key.toString(), entry.value));
    }

    if (options.stableKeyOrder) {
      entries.sort((a, b) => a.key.compareTo(b.key));
    }

    for (final entry in entries) {
      out[entry.key] = normalizeJsonValue(entry.value, options);
    }
    return out;
  }

  throw TokenPackException('unsupported JSON model type: ${value.runtimeType}');
}
