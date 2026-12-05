/// Decide over minimum costs for caller-supplied candidate readings.
Map<String, Object?> candidateDecision(List<num> costs) {
  if (costs.any((x) => !x.isFinite || x < 0)) {
    throw RangeError('Costs must be finite nonnegative numbers');
  }
  final n = costs.length;
  final matches = costs.where((x) => x == 0).length;
  final String kind;
  final String? value;
  final String? reason;
  if (n == 0) {
    kind = 'unavailable';
    value = null;
    reason = 'No candidate pronunciations';
  } else if (matches == n) {
    kind = 'observed';
    value = 'pass';
    reason = null;
  } else if (matches == 0) {
    kind = 'observed';
    value = 'fail';
    reason = null;
  } else {
    kind = 'uncertain';
    value = null;
    reason = 'Candidate pronunciations disagree';
  }
  return {
    'kind': kind,
    'value': value,
    'reason': reason,
    'candidateCount': n,
    'matchingCount': matches
  };
}
