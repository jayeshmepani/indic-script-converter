/// Adjust a complete caller-defined family; preserve input order.
Map<String, Object?> adjustPValues(List<num> values, String method) {
  if (method != 'bonferroni' && method != 'benjamini-hochberg') {
    throw ArgumentError('Unknown adjustment method');
  }
  if (values.any((p) => !p.isFinite || p < 0 || p > 1)) {
    throw RangeError('p-values must be finite numbers in [0, 1]');
  }
  final n = values.length;
  if (n == 0) {
    return {
      'kind': 'unavailable',
      'value': null,
      'reason': 'Empty hypothesis family',
      'method': method,
      'familySize': 0
    };
  }
  final adjusted = List<double>.filled(n, 0);
  if (method == 'bonferroni') {
    for (var i = 0; i < n; i++) {
      final value = values[i].toDouble() * n;
      adjusted[i] = value > 1 ? 1 : value;
    }
  } else {
    final order = List<int>.generate(n, (i) => i);
    order.sort((a, b) {
      final result = values[a].compareTo(values[b]);
      return result == 0 ? a.compareTo(b) : result;
    });
    var running = 1.0;
    for (var rank = n; rank > 0; rank--) {
      final i = order[rank - 1];
      final value = values[i].toDouble() * n / rank;
      if (value < running) running = value;
      adjusted[i] = running;
    }
  }
  return {
    'kind': 'observed',
    'value': adjusted,
    'reason': null,
    'method': method,
    'familySize': n
  };
}

/// Exact two-sided sign-flip test for up to 20 integer paired differences.
Map<String, Object?> exactPairedSignFlip(List<int> differences,
    [String alternative = 'two-sided']) {
  if (!['two-sided', 'greater', 'less'].contains(alternative)) {
    throw ArgumentError('Unknown alternative');
  }
  final label = alternative == 'two-sided'
      ? 'two-sided absolute sum'
      : alternative == 'greater'
          ? 'greater signed sum'
          : 'less signed sum';
  if (differences.length > 20) {
    throw RangeError('At most 20 paired differences are supported');
  }
  var magnitude = 0;
  for (final d in differences) {
    if (d < -9007199254740991 || d > 9007199254740991) {
      throw RangeError('Differences must be safe integers');
    }
    if (d.abs() > 9007199254740991 - magnitude) {
      throw RangeError(
          'Sum of absolute differences exceeds safe integer range');
    }
    magnitude += d.abs();
  }
  final n = differences.length;
  final base = <String, Object?>{
    'pairCount': n,
    'alternative': label,
    'method': 'exact sign flips'
  };
  if (n == 0) {
    return {
      ...base,
      'kind': 'unavailable',
      'value': null,
      'reason': 'No paired differences',
      'observedSum': null,
      'extremeCount': 0,
      'assignmentCount': 0
    };
  }
  final observed = differences.fold<int>(0, (sum, x) => sum + x);
  final assignments = 1 << n;
  var extreme = 0;
  for (var mask = 0; mask < assignments; mask++) {
    var total = 0;
    for (var i = 0; i < n; i++) {
      total += ((mask >> i) & 1) == 1 ? differences[i] : -differences[i];
    }
    if (alternative == 'two-sided'
        ? total.abs() >= observed.abs()
        : alternative == 'greater'
            ? total >= observed
            : total <= observed) {
      extreme++;
    }
  }
  return {
    ...base,
    'kind': 'observed',
    'value': extreme / assignments,
    'reason': null,
    'observedSum': observed,
    'extremeCount': extreme,
    'assignmentCount': assignments
  };
}
