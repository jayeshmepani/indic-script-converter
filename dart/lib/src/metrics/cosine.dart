import 'dart:math' as math;

/// Cosine similarity for caller-supplied finite feature vectors.
Map<String, Object?> cosineSimilarity(List<num> left, List<num> right) {
  if (left.length != right.length) {
    throw ArgumentError('Vector dimensions must match');
  }
  if ([...left, ...right].any((x) => !x.isFinite)) {
    throw ArgumentError('Vector elements must be finite binary64 numbers');
  }
  var a = 0.0;
  var b = 0.0;
  for (var i = 0; i < left.length; i++) {
    a = math.max(a, left[i].abs().toDouble());
    b = math.max(b, right[i].abs().toDouble());
  }
  final valid = a != 0 && b != 0;
  var dot = 0.0;
  var na = 0.0;
  var nb = 0.0;
  if (valid) {
    for (var i = 0; i < left.length; i++) {
      final x = left[i] / a;
      final y = right[i] / b;
      dot += x * y;
      na += x * x;
      nb += y * y;
    }
  }
  return {
    'kind': valid ? 'observed' : 'unavailable',
    'value': valid ? dot / math.sqrt(na * nb) : null,
    'reason': valid ? null : 'A vector has zero norm',
    'dimension': left.length,
    'scaledDot': valid ? dot : null,
    'scaledNormSquaredLeft': valid ? na : null,
    'scaledNormSquaredRight': valid ? nb : null,
    'scaleLeft': a,
    'scaleRight': b,
    'unit': 'caller-supplied feature vector',
  };
}

/// Maximum cosine, raw comparator distance and bounded novelty.
Map<String, Object?> comparatorNovelty(
    List<num> target, List<List<num>> comparators) {
  final targetStatus = cosineSimilarity(target, target);
  final comparisons = comparators.map((v) => cosineSimilarity(target, v)).toList();
  final reason = comparisons.isEmpty
      ? 'No comparator vectors supplied'
      : targetStatus['kind'] != 'observed' ||
              comparisons.any((p) => p['kind'] != 'observed')
          ? 'A vector has zero norm'
          : null;
  double? maximum;
  if (reason == null) {
    maximum = comparisons
        .map((p) => (p['value'] as num).toDouble())
        .reduce(math.max);
  }
  return {
    'kind': reason == null ? 'observed' : 'unavailable',
    'reason': reason,
    'maximumSimilarity': maximum,
    'rawDistance': maximum == null ? null : 1 - maximum,
    'boundedNovelty': maximum == null ? null : 1 - (1 + maximum) / 2,
    'comparatorCount': comparisons.length,
    'comparisons': comparisons,
    'unit': 'caller-supplied feature vector',
  };
}
