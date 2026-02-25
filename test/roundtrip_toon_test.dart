import 'dart:math';

import 'package:test/test.dart';
import 'package:token_pack/token_pack.dart';

void main() {
  test('toon roundtrip random json values', () {
    final provider = ToonProvider();
    final rng = Random(20260225);
    for (var i = 0; i < 200; i++) {
      final value = _randJson(rng, depth: 0);
      final encoded = encodeJson(value, provider: provider);
      final decoded = decodeJson(encoded, provider: provider);
      final expected = normalizeForCompare(value);
      expect(
        deepEqualJson(decoded, expected),
        isTrue,
        reason: 'encoded=\\n$encoded\\nexpected=$expected\\ndecoded=$decoded',
      );
    }
  });
}

Object? normalizeForCompare(Object? value) {
  if (value is Map) {
    final out = <String, Object?>{};
    final keys = value.keys.map((e) => e.toString()).toList()..sort();
    for (final k in keys) {
      out[k] = normalizeForCompare(value[k]);
    }
    return out;
  }
  if (value is List) {
    return value.map(normalizeForCompare).toList();
  }
  return value;
}

Object? _randJson(Random rng, {required int depth}) {
  if (depth >= 4) {
    return _randLeaf(rng);
  }
  final pick = rng.nextInt(8);
  if (pick < 4) {
    return _randLeaf(rng);
  }
  if (pick < 6) {
    final len = 1 + rng.nextInt(3);
    return List.generate(len, (_) {
      final childPick = rng.nextInt(3);
      if (childPick == 0) {
        return _randLeaf(rng);
      }
      return _randMapOnly(rng, depth: depth + 1);
    });
  }
  return _randMapOnly(rng, depth: depth + 1);
}

Object? _randLeaf(Random rng) {
  switch (rng.nextInt(5)) {
    case 0:
      return null;
    case 1:
      return rng.nextBool();
    case 2:
      return rng.nextInt(10000) - 5000;
    case 3:
      return rng.nextDouble() * 1000 - 500;
    default:
      return 's_${rng.nextInt(1000)}';
  }
}

Map<String, Object?> _randMapOnly(Random rng, {required int depth}) {
  final len = 1 + rng.nextInt(3);
  final map = <String, Object?>{};
  for (var i = 0; i < len; i++) {
    map['k${rng.nextInt(8)}_$i'] =
        depth >= 4 ? _randLeaf(rng) : _randJson(rng, depth: depth + 1);
  }
  return map;
}
