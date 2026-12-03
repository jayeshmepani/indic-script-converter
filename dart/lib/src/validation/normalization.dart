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

/// Scale against type-7 quantiles of a fixed training reference.
Map<String, Object?> referencePercentileClip(
    num value, List<num> reference, num lowerQuantile, num upperQuantile) {
  if (reference.isEmpty) {
    throw ArgumentError('Reference must be a nonempty list of finite numbers');
  }
  if (![value, lowerQuantile, upperQuantile, ...reference]
      .every((v) => v.isFinite)) {
    throw ArgumentError('Inputs must be finite numbers');
  }
  if (!(0 <= lowerQuantile &&
      lowerQuantile < upperQuantile &&
      upperQuantile <= 1)) {
    throw ArgumentError('Quantiles must satisfy 0 <= lower < upper <= 1');
  }
  final ordered = reference.map((v) => v.toDouble()).toList()..sort();
  double quantile(num p) {
    final h = (ordered.length - 1) * p;
    final lo = h.floor();
    final hi = h.ceil();
    final fraction = h - lo;
    if (ordered[lo] == ordered[hi]) return ordered[lo];
    if (ordered[lo].abs() < 2.2250738585072014e-308 &&
        ordered[hi].abs() < 2.2250738585072014e-308) {
      const scale = 4503599627370496.0;
      return ((ordered[lo] * scale) * (1 - fraction) +
              (ordered[hi] * scale) * fraction) /
          scale;
    }
    return ordered[lo] * (1 - fraction) + ordered[hi] * fraction;
  }

  return {
    ...referenceMinMax(value, quantile(lowerQuantile), quantile(upperQuantile)),
    'referenceCount': ordered.length,
    'lowerQuantile': lowerQuantile.toDouble(),
    'upperQuantile': upperQuantile.toDouble(),
    'quantileMethod': 'type-7-linear',
  };
}
