import 'dart:math' as math;

/// Honoré R for caller-supplied tokens, without implicit normalization.
Map<String, Object?> honoreR(List<String> tokens) {
  final counts = <String, int>{};
  for (final token in tokens) {
    counts[token] = (counts[token] ?? 0) + 1;
  }
  final n = tokens.length;
  final v = counts.length;
  final v1 = counts.values.where((count) => count == 1).length;
  final valid = v > 0 && v1 < v;
  return {
    'kind': valid ? 'observed' : 'unavailable',
    'value': valid ? 100 * math.log(n) / (1 - v1 / v) : null,
    'reason': valid ? null : 'At least one repeated type required',
    'tokenCount': n,
    'typeCount': v,
    'hapaxCount': v1,
    'unit': 'caller-supplied tokens',
  };
}
