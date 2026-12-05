import 'dart:math' as math;

/// Maas a² for caller-supplied tokens, without implicit normalization.
Map<String, Object?> maasASquared(List<String> tokens) {
  final n = tokens.length;
  final v = tokens.toSet().length;
  final valid = n > 1;
  final logN = valid ? math.log(n) : 0.0;
  return {
    'kind': valid ? 'observed' : 'unavailable',
    'value': valid ? (logN - math.log(v)) / (logN * logN) : null,
    'reason': valid ? null : 'At least two tokens required',
    'tokenCount': n,
    'typeCount': v,
    'unit': 'caller-supplied tokens',
  };
}
