import 'dart:math';

import 'package:test/test.dart';
import 'package:token_pack/token_pack.dart';

void main() {
  test('ison document roundtrip', () {
    final rng = Random(42);
    for (var i = 0; i < 80; i++) {
      final doc = _randDoc(rng);
      final text = dumpIsonDocument(doc);
      final parsed = parseIsonDocument(text);
      expect(_docsEqual(doc, parsed), isTrue, reason: text);
    }
  });
}

IsonDocument _randDoc(Random rng) {
  final doc = IsonDocument();
  final blockCount = 1 + rng.nextInt(3);
  for (var b = 0; b < blockCount; b++) {
    final block = IsonBlock(kind: 'table', name: 't$b');
    block.fields.addAll(['id', 'name', 'score', 'active']);
    block.fieldInfo.addAll([
      const IsonFieldInfo(name: 'id', type: 'int'),
      const IsonFieldInfo(name: 'name', type: 'string'),
      const IsonFieldInfo(name: 'score', type: 'float'),
      const IsonFieldInfo(name: 'active', type: 'bool'),
    ]);

    final rows = 1 + rng.nextInt(4);
    for (var i = 0; i < rows; i++) {
      block.rows.add({
        'id': i + 1,
        'name': 'u_${rng.nextInt(1000)}',
        'score': double.parse((rng.nextDouble() * 100).toStringAsFixed(2)),
        'active': rng.nextBool(),
      });
    }
    doc.blocks.add(block);
  }
  return doc;
}

bool _docsEqual(IsonDocument a, IsonDocument b) {
  if (a.blocks.length != b.blocks.length) {
    return false;
  }
  for (var i = 0; i < a.blocks.length; i++) {
    final x = a.blocks[i];
    final y = b.blocks[i];
    if (x.kind != y.kind || x.name != y.name) {
      return false;
    }
    if (x.fields.length != y.fields.length) {
      return false;
    }
    for (var j = 0; j < x.fields.length; j++) {
      if (x.fields[j] != y.fields[j]) {
        return false;
      }
    }
    if (x.rows.length != y.rows.length) {
      return false;
    }
    for (var r = 0; r < x.rows.length; r++) {
      if (!deepEqualJson(x.rows[r], y.rows[r])) {
        return false;
      }
    }
  }
  return true;
}
