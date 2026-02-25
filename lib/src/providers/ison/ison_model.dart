class IsonReference {
  const IsonReference(this.id, {this.type});

  final String id;
  final String? type;

  String toIson() => type == null ? ':$id' : ':$type:$id';
}

class IsonFieldInfo {
  const IsonFieldInfo({
    required this.name,
    this.type,
    this.isComputed = false,
  });

  final String name;
  final String? type;
  final bool isComputed;
}

class IsonBlock {
  IsonBlock({required this.kind, required this.name});

  final String kind;
  final String name;
  final List<Map<String, Object?>> rows = <Map<String, Object?>>[];
  final List<Map<String, Object?>> summaryRows = <Map<String, Object?>>[];
  final List<String> fields = <String>[];
  final List<IsonFieldInfo> fieldInfo = <IsonFieldInfo>[];
}

class IsonDocument {
  final List<IsonBlock> blocks = <IsonBlock>[];

  IsonBlock? getBlock(String name) {
    for (final b in blocks) {
      if (b.name == name) {
        return b;
      }
    }
    return null;
  }

  Map<String, Object?> toDict() {
    final out = <String, Object?>{};
    for (final block in blocks) {
      out[block.name] = block.rows
          .map((row) => row.map((k, v) {
                if (v is IsonReference) {
                  return MapEntry(
                      k, <String, Object?>{'\$ref': v.id, 'type': v.type});
                }
                return MapEntry(k, v);
              }))
          .toList();
    }
    return out;
  }
}

IsonDocument isonDocumentFromDict(
  Map<String, Object?> data, {
  String kind = 'table',
}) {
  final doc = IsonDocument();

  for (final entry in data.entries) {
    final name = entry.key;
    final value = entry.value;
    if (value is! List) {
      continue;
    }

    final block = IsonBlock(kind: kind, name: name);
    final seen = <String>{};
    for (final row in value) {
      if (row is! Map) {
        continue;
      }
      final normalized = <String, Object?>{};
      for (final kv in row.entries) {
        final k = kv.key.toString();
        seen.add(k);
        normalized[k] = kv.value;
      }
      block.rows.add(normalized);
    }

    block.fields.addAll(seen);
    for (final field in block.fields) {
      block.fieldInfo.add(IsonFieldInfo(name: field));
    }
    doc.blocks.add(block);
  }

  return doc;
}
