import 'dart:math' as math;

/// HD-D for caller-supplied tokens sampled without replacement.
Map<String, Object?> hdD(List<String> tokens, int sampleSize) {
  if (sampleSize <= 0 || sampleSize > 9007199254740991) {
    throw RangeError('Sample size must be a positive safe integer');
  }
  final counts = <String, int>{};
  for (final token in tokens) {
    counts[token] = (counts[token] ?? 0) + 1;
  }
  final n = tokens.length;
  final valid = n >= sampleSize;
  double? expected;
  if (valid) {
    expected = 0;
    for (final frequency in counts.values) {
      final draws = math.min(sampleSize, frequency);
      final marked = math.max(sampleSize, frequency);
      var probability = 0.0;
      for (var k = 0; k < draws; k++) {
        probability += (1 - probability) * (marked / (n - k));
      }
      expected += probability;
    }
  }
  return {
    'kind': valid ? 'observed' : 'unavailable',
    'value': valid ? expected! / sampleSize : null,
    'reason': valid ? null : 'Insufficient tokens for sample',
    'tokenCount': n,
    'typeCount': counts.length,
    'sampleSize': sampleSize,
    'expectedTypes': expected,
    'unit': 'caller-supplied tokens',
  };
}
