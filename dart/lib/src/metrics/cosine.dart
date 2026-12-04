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
Map<String, Object?> comparatorNovelty(List<num> target, List<List<num>> pool) {
  final targetStatus = cosineSimilarity(target, target);
  final comparisons = <Map<String, Object?>>[];
  for (final vector in pool) {
    comparisons.add(cosineSimilarity(target, vector));
  }
  var reason = comparisons.isEmpty ? 'No comparator vectors supplied' : null;
  if (reason == null && targetStatus['kind'] != 'observed') {
    reason = 'A vector has zero norm';
  }
  double? maximum;
  for (final pair in comparisons) {
    if (pair['kind'] != 'observed') {
      reason = 'A vector has zero norm';
    } else {
      final value = (pair['value']! as num).toDouble();
      if (maximum == null || value > maximum) maximum = value;
    }
  }
  if (reason != null) maximum = null;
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

/// Mean cosine of every adjacent pair of supplied vectors.
Map<String, Object?> adjacentCohesion(List<List<num>> vectors) {
  for (final vector in vectors) {
    cosineSimilarity(vector, vector);
  }
  final comparisons = <Map<String, Object?>>[];
  for (var i = 0; i + 1 < vectors.length; i++) {
    comparisons.add(cosineSimilarity(vectors[i], vectors[i + 1]));
  }
  var reason = vectors.length < 2 ? 'At least two vectors required' : null;
  if (reason == null && comparisons.any((p) => p['kind'] != 'observed')) {
    reason = 'A vector has zero norm';
  }
  var total = 0.0;
  if (reason == null) {
    for (final pair in comparisons) {
      total += (pair['value']! as num).toDouble();
    }
  }
  return {
    'kind': reason == null ? 'observed' : 'unavailable',
    'value': reason == null ? total / comparisons.length : null,
    'reason': reason,
    'numerator': reason == null ? total : null,
    'denominator': comparisons.length,
    'vectorCount': vectors.length,
    'comparisons': comparisons,
    'unit': 'adjacent vector pair',
  };
}

/// Mean absolute difference of equally ordered, already standardized features.
Map<String, Object?> burrowsDelta(List<num> left, List<num> right) {
  if (left.length != right.length) {
    throw ArgumentError('Vector dimensions must match');
  }
  if ([...left, ...right].any((x) => !x.isFinite)) {
    throw ArgumentError('Vector elements must be finite binary64 numbers');
  }
  final n = left.length;
  if (n == 0) {
    return {
      'kind': 'unavailable',
      'value': null,
      'reason': 'No common features',
      'dimension': 0,
      'scale': null,
      'scaledMean': null,
      'scaledByHalf': false,
      'unit': 'standardized feature'
    };
  }
  var diffs = List<double>.generate(
      n, (i) => (left[i].toDouble() - right[i].toDouble()).abs());
  final half = diffs.any((d) => !d.isFinite);
  if (half) {
    diffs = List<double>.generate(n, (i) => (left[i] / 2 - right[i] / 2).abs());
  }
  var scale = 0.0;
  for (final d in diffs) {
    scale = math.max(scale, d);
  }
  var mean = 0.0;
  if (scale > 0) {
    for (final d in diffs) {
      mean += (d / scale) / n;
    }
  }
  var value = scale * mean;
  if (half) {
    value *= 2;
  }
  final finite = value.isFinite;
  return {
    'kind': finite ? 'observed' : 'unavailable',
    'value': finite ? value : null,
    'reason': finite ? null : 'Delta exceeds the finite numeric range',
    'dimension': n,
    'scale': scale,
    'scaledMean': mean,
    'scaledByHalf': half,
    'unit': 'standardized feature'
  };
}
