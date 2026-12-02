import 'dart:math' as math;

/// Herdan C over caller-supplied tokens; no implicit normalization.
Map<String, Object?> herdanC(List<String> tokens) {
  final n = tokens.length;
  final v = tokens.toSet().length;
  final valid = n > 1;
  return {
    'kind': valid ? 'observed' : 'unavailable',
    'value': valid ? math.log(v) / math.log(n) : null,
    'reason': valid ? null : 'At least two tokens required',
    'tokenCount': n,
    'typeCount': v,
    'unit': 'caller-supplied tokens',
  };
}
