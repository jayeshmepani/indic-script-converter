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
