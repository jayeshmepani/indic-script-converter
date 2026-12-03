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
