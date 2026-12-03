import 'dart:math' as math;

/// Unsmoothed 2x2 likelihood-ratio statistic; no p-value is inferred.
Map<String, Object?> likelihoodRatioG2(int a, int b, int c, int d) {
  const limit = 67108863;
  final cells = [a, b, c, d];
  if (cells.any((x) => x < 0 || x > limit)) {
    throw RangeError(
        'Counts must be nonnegative integers within the supported limit');
  }
  final total = a + b + c + d;
  if (total > limit) {
    throw RangeError('Table total exceeds the supported limit');
  }
  final rows = [a + b, c + d];
  final cols = [a + c, b + d];
  final expected = total == 0
      ? null
      : rows.map((r) => cols.map((k) => r * k / total).toList()).toList();
  final result = <String, Object?>{
    'kind': total == 0 ? 'unavailable' : 'observed',
    'value': null,
    'reason': total == 0 ? 'Empty table' : null,
    'observed': [
      [a, b],
      [c, d]
    ],
    'expected': expected,
    'rowTotals': rows,
    'columnTotals': cols,
    'totalCount': total,
    'degenerate': total != 0 && (rows.contains(0) || cols.contains(0)),
    'maxTotal': limit
  };
  if (total == 0) return result;
  final determinant = a * d - b * c;
  var sum = 0.0;
  for (var i = 0; i < 4; i++) {
    final row = rows[i ~/ 2];
    final col = cols[i % 2];
    final obs = cells[i];
    if (row == 0 || col == 0) continue;
    final e = row * col / total;
    if (obs == 0) {
      sum += e;
      continue;
    }
    final z = (i == 0 || i == 3 ? determinant : -determinant) / (row * col);
    double h;
    if (z.abs() < 0.01) {
      h = 0;
      var power = z * z;
      for (var k = 2; k <= 12; k++) {
        h += (k.isEven ? 1 : -1) * power / (k * (k - 1));
        power *= z;
      }
    } else {
      h = (1 + z) * math.log(1 + z) - z;
    }
    sum += e * h;
  }
  result['value'] = 2 * sum;
  return result;
}
