bool deepEqualJson(Object? a, Object? b) {
  if (identical(a, b)) {
    return true;
  }
  if (a == null || b == null) {
    return a == b;
  }
  if (a is num && b is num) {
    return a == b;
  }
  if (a is String && b is String) {
    return a == b;
  }
  if (a is bool && b is bool) {
    return a == b;
  }
  if (a is List && b is List) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (!deepEqualJson(a[i], b[i])) {
        return false;
      }
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) {
      return false;
    }
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key)) {
        return false;
      }
      if (!deepEqualJson(entry.value, b[entry.key])) {
        return false;
      }
    }
    return true;
  }
  return false;
}
