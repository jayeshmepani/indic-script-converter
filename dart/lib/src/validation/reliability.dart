/// Nominal Cohen's kappa over aligned, complete rating pairs.
Map<String, Object?> cohenKappa(List<String?> raterA, List<String?> raterB) {
  if (raterA.length != raterB.length) {
    throw ArgumentError('Rating lists must have equal length');
  }
  final indices = <String, int>{};
  final countsA = <int>[];
  final countsB = <int>[];
  final cells = <(int, int), int>{};
  var evaluated = 0;
  var agreements = 0;
  for (var i = 0; i < raterA.length; i++) {
    final a = raterA[i];
    final b = raterB[i];
    if (a == null || b == null) continue;
    for (final label in [a, b]) {
      if (!indices.containsKey(label)) {
        indices[label] = indices.length;
        countsA.add(0);
        countsB.add(0);
      }
    }
    final row = indices[a]!;
    final col = indices[b]!;
    countsA[row]++;
    countsB[col]++;
    final key = (row, col);
    cells[key] = (cells[key] ?? 0) + 1;
    if (a == b) agreements++;
    evaluated++;
  }
  double? observedAgreement;
  double? expectedAgreement;
  double? numerator;
  double? denominator;
  double? value;
  if (evaluated > 0) {
    observedAgreement = agreements / evaluated;
    var chance = 0.0;
    for (var i = 0; i < indices.length; i++) {
      chance += (countsA[i] / evaluated) * (countsB[i] / evaluated);
    }
    expectedAgreement = chance;
    numerator = observedAgreement - chance;
    denominator = 1 - chance;
    if (denominator != 0) value = numerator / denominator;
  }
  String? reason;
  if (evaluated == 0) {
    reason = 'No complete rating pairs';
  } else if (value == null) {
    reason = 'Expected agreement is one';
  }
  return {
    'kind': value == null ? 'unavailable' : 'observed',
    'value': value,
    'reason': reason,
    'unit': 'item',
    'totalItems': raterA.length,
    'evaluatedItems': evaluated,
    'excludedItems': raterA.length - evaluated,
    'coverage': raterA.isEmpty ? null : evaluated / raterA.length,
    'agreementCount': agreements,
    'observedAgreement': observedAgreement,
    'expectedAgreement': expectedAgreement,
    'numerator': numerator,
    'denominator': denominator,
    'labels': indices.keys.toList(),
    'raterACounts': countsA,
    'raterBCounts': countsB,
    'confusion': [
      for (final entry in cells.entries)
        {'row': entry.key.$1, 'column': entry.key.$2, 'count': entry.value},
    ],
  };
}

/// Weighted ordinal kappa with linear or quadratic disagreement.
Map<String, Object?> weightedCohenKappa(
  List<String?> raterA,
  List<String?> raterB,
  List<String> order,
  String weighting,
) {
  if (order.length < 2 || order.toSet().length != order.length) {
    throw ArgumentError('Expected at least two distinct ordered string labels');
  }
  if (weighting != 'linear' && weighting != 'quadratic') {
    throw ArgumentError('Weighting must be linear or quadratic');
  }
  final nominal = cohenKappa(raterA, raterB);
  final ranks = {for (var i = 0; i < order.length; i++) order[i]: i};
  final labels = nominal['labels']! as List<String>;
  if (labels.any((label) => !ranks.containsKey(label))) {
    throw ArgumentError('Complete rating pairs must use declared labels');
  }
  final n = nominal['evaluatedItems']! as int;
  double? observed;
  double? expected;
  double? value;
  if (n > 0) {
    final positions = labels.map((label) => ranks[label]!).toList();
    double penalty(int row, int column) {
      final distance =
          (positions[row] - positions[column]).abs() / (order.length - 1);
      return weighting == 'quadratic' ? distance * distance : distance;
    }

    final cells = nominal['confusion']! as List<Map<String, int>>;
    var observedSum = 0.0;
    for (final cell in cells) {
      observedSum +=
          (cell['count']! / n) * penalty(cell['row']!, cell['column']!);
    }
    final countsA = nominal['raterACounts']! as List<int>;
    final countsB = nominal['raterBCounts']! as List<int>;
    var expectedSum = 0.0;
    for (var row = 0; row < countsA.length; row++) {
      for (var column = 0; column < countsB.length; column++) {
        expectedSum +=
            ((countsA[row] / n) * (countsB[column] / n)) * penalty(row, column);
      }
    }
    observed = observedSum;
    expected = expectedSum;
    if (expectedSum > 0) value = 1 - observedSum / expectedSum;
  }
  String? reason;
  if (n == 0) {
    reason = 'No complete rating pairs';
  } else if (value == null) {
    reason = 'Expected weighted disagreement is zero';
  }
  return {
    'kind': value == null ? 'unavailable' : 'observed',
    'value': value,
    'reason': reason,
    'weighting': weighting,
    'categoryOrder': List<String>.of(order),
    'observedDisagreement': observed,
    'expectedDisagreement': expected,
    'nominal': nominal,
  };
}

/// Fleiss' kappa from equally rated item-by-category count rows.
Map<String, Object?> fleissKappa(List<List<int>> counts) {
  final width = counts.isEmpty ? 0 : counts.first.length;
  int? ratings;
  for (final row in counts) {
    if (width == 0 || row.length != width) {
      throw ArgumentError('Count rows must have the same positive width');
    }
    var total = 0;
    for (final count in row) {
      if (count < 0 || count > 9007199254740991) {
        throw ArgumentError('Counts must be nonnegative safe integers');
      }
      total += count;
      if (total > 9007199254740991) {
        throw ArgumentError(
            'Each item must have the same safe rating count of at least two');
      }
    }
    if (total < 2 || (ratings != null && total != ratings)) {
      throw ArgumentError(
          'Each item must have the same safe rating count of at least two');
    }
    ratings = total;
  }
  final itemAgreements = <double>[];
  final proportions = List<double>.filled(width, 0);
  double? observed;
  double? expected;
  double? numerator;
  double? denominator;
  double? value;
  if (counts.isNotEmpty) {
    final n = ratings!;
    for (final row in counts) {
      var agreement = 0.0;
      for (var j = 0; j < width; j++) {
        final proportion = row[j] / n;
        proportions[j] += proportion / counts.length;
        agreement += proportion * ((row[j] - 1) / (n - 1));
      }
      itemAgreements.add(agreement);
    }
    observed = itemAgreements.fold<double>(0, (a, b) => a + b) / counts.length;
    for (var j = 0; j < width; j++) {
      if (counts.every((row) => row[j] == n)) {
        for (var k = 0; k < width; k++) {
          proportions[k] = k == j ? 1 : 0;
        }
        break;
      }
    }
    expected = proportions.fold<double>(0, (sum, p) => sum + p * p);
    numerator = observed - expected;
    denominator = 1 - expected;
    if (denominator > 0) value = numerator / denominator;
  }
  String? reason;
  if (counts.isEmpty) {
    reason = 'No rated items';
  } else if (value == null) {
    reason = 'Expected agreement is one';
  }
  return {
    'kind': value == null ? 'unavailable' : 'observed',
    'value': value,
    'reason': reason,
    'unit': 'item',
    'itemCount': counts.length,
    'categoryCount': width,
    'ratingsPerItem': ratings,
    'itemAgreements': itemAgreements,
    'categoryProportions': proportions,
    'observedAgreement': observed,
    'expectedAgreement': expected,
    'numerator': numerator,
    'denominator': denominator,
  };
}
