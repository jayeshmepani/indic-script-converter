/// Standardize against caller-supplied fixed reference statistics.
Map<String, Object?> referenceZScore(
  num value,
  num mean,
  num standardDeviation,
) {
  if (!value.isFinite || !mean.isFinite || !standardDeviation.isFinite) {
    throw ArgumentError('Inputs must be finite numbers');
  }
  if (standardDeviation < 0) {
    throw ArgumentError('Standard deviation must be nonnegative');
  }
  final x = value.toDouble();
  final m = mean.toDouble();
  final sd = standardDeviation.toDouble();
  final result = <String, Object?>{
    'kind': 'unavailable',
    'value': null,
    'reason': null,
    'input': x,
    'referenceMean': m,
    'referenceStandardDeviation': sd,
  };
  if (sd == 0) {
    result['reason'] = 'Reference standard deviation is zero';
    return result;
  }
  final delta = x - m;
  final score = delta.isFinite ? delta / sd : x / sd - m / sd;
  if (!score.isFinite) {
    result['reason'] = 'Result is outside the finite numeric range';
    return result;
  }
  result['kind'] = 'observed';
  result['value'] = score;
  return result;
}

/// Scale to [0, 1] against a fixed reference range, clipping held-out values.
Map<String, Object?> referenceMinMax(num value, num minimum, num maximum) {
  if (!value.isFinite || !minimum.isFinite || !maximum.isFinite) {
    throw ArgumentError('Inputs must be finite numbers');
  }
  final x = value.toDouble();
  final lo = minimum.toDouble();
  final hi = maximum.toDouble();
  if (hi < lo) {
    throw ArgumentError('Reference maximum must be at least the minimum');
  }

  final clipped = x.clamp(lo, hi);
  final scale = (hi - lo).isFinite ? 1 : 2;
  final numerator = clipped / scale - lo / scale;
  final denominator = hi / scale - lo / scale;
  return {
    'kind': denominator > 0 ? 'observed' : 'unavailable',
    'value': denominator > 0 ? numerator / denominator : null,
    'reason': denominator > 0 ? null : 'Reference range is zero',
    'input': x,
    'referenceMinimum': lo,
    'referenceMaximum': hi,
    'clipped': denominator > 0 ? clipped != x : null,
    'numerator': numerator,
    'denominator': denominator,
    'differenceScale': scale,
  };
}
