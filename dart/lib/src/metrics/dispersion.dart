import 'dart:math' as math;

import '../../text_inspection.dart';

/// Describe caller-supplied nonnegative integer lengths.
Map<String, Object?> lengthDispersion(List<int> lengths) {
  if (lengths.any((x) => x < 0 || x > 9007199254740991)) {
    throw RangeError('Lengths must be nonnegative safe integers');
  }
  final n = lengths.length;
  if (n == 0) {
    return {
      'kind': 'unavailable',
      'reason': 'No lengths',
      'count': 0,
      'mean': null,
      'median': null,
      'variance': null,
      'standardDeviation': null,
      'coefficientOfVariation': null,
      'histogramEntropyBits': null,
      'cvReason': 'No lengths'
    };
  }
  final origin = lengths[0].toDouble();
  var total = 0.0;
  for (final x in lengths) {
    total += x.toDouble() - origin;
  }
  final offset = total / n;
  final mean = origin + offset;
  final ordered = List<int>.of(lengths)..sort();
  final middle = n ~/ 2;
  final median = n.isOdd
      ? ordered[middle].toDouble()
      : ordered[middle - 1] / 2 + ordered[middle] / 2;
  var squares = 0.0;
  for (final x in lengths) {
    final delta = x.toDouble() - origin - offset;
    squares += delta * delta;
  }
  final variance = squares / n;
  final sd = math.sqrt(variance);
  return {
    'kind': 'observed',
    'reason': null,
    'count': n,
    'mean': mean,
    'median': median,
    'variance': variance,
    'standardDeviation': sd,
    'coefficientOfVariation': mean == 0 ? null : sd / mean,
    'histogramEntropyBits': inspectTokenStatistics(
        lengths.map((x) => x.toString()).toList())['entropyBits'],
    'cvReason': mean == 0 ? 'Mean is zero' : null
  };
}
