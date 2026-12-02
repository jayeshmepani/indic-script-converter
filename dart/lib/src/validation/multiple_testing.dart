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
