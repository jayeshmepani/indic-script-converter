import 'dart:math' as math;

/// Unsmoothed PMI in bits for a caller-declared common event sample.
Map<String, Object?> pointwiseMutualInformation(
    int joint, int xCount, int yCount, int total) {
  if ([joint, xCount, yCount, total]
      .any((n) => n < 0 || n > 9007199254740991)) {
    throw RangeError('Counts must be safe nonnegative integers');
  }
  if (xCount > total ||
      yCount > total ||
      joint > math.min(xCount, yCount) ||
      joint < xCount - (total - yCount)) {
    throw RangeError('Counts do not describe a valid joint event table');
  }
  final value = joint == 0
      ? null
      : (math.log(joint / xCount) - math.log(yCount / total)) / math.ln2;
  return {
    'kind': joint == 0 ? 'unavailable' : 'observed',
    'value': value,
    'reason':
        joint == 0 ? 'PMI is not finite without positive joint count' : null,
    'jointCount': joint,
    'xCount': xCount,
    'yCount': yCount,
    'totalCount': total,
    'unit': 'bits',
    'smoothing': 'none'
  };
}

/// Conditional entropy H(Y|X), using the supplied X-by-Y joint counts.
Map<String, Object?> conditionalEntropy(List<List<int>> counts) {
  final width = counts.isEmpty ? 0 : counts.first.length;
  if (counts.any((row) => row.length != width)) {
    throw RangeError('Counts must be rectangular');
  }
  var total = 0;
  final rowTotals = <int>[];
  for (final row in counts) {
    var sum = 0;
    for (final n in row) {
      if (n < 0 || n > 9007199254740991 - total) {
        throw RangeError(
            'Counts must be nonnegative safe integers with a safe total');
      }
      total += n;
      sum += n;
    }
    rowTotals.add(sum);
  }
  double? value;
  if (total > 0) {
    value = 0;
    for (var i = 0; i < counts.length; i++) {
      for (final n in counts[i]) {
        if (n > 0) {
          value =
              value! - (n / total) * (math.log(n / rowTotals[i]) / math.ln2);
        }
      }
    }
  }
  return {
    'kind': total > 0 ? 'observed' : 'unavailable',
    'value': value,
    'reason': total > 0 ? null : 'Joint sample is empty',
    'totalCount': total,
    'rowTotals': rowTotals,
    'unit': 'bits',
    'smoothing': 'none'
  };
}
