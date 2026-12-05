import 'dart:math';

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
          'Each item must have the same safe rating count of at least two',
        );
      }
    }
    if (total < 2 || (ratings != null && total != ratings)) {
      throw ArgumentError(
        'Each item must have the same safe rating count of at least two',
      );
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

/// Pearson correlation of average ranks for complete paired observations.
Map<String, Object?> spearmanRho(List<num?> x, List<num?> y) {
  if (x.length != y.length) {
    throw ArgumentError('Observation lists must have equal length');
  }
  if ([...x, ...y].any((v) => v != null && !v.isFinite)) {
    throw ArgumentError('Observations must be finite numbers or null');
  }
  final pairs = <(double, double)>[];
  for (var i = 0; i < x.length; i++) {
    if (x[i] != null && y[i] != null) {
      pairs.add((x[i]!.toDouble(), y[i]!.toDouble()));
    }
  }
  List<double> ranks(List<double> values) {
    final order = List<int>.generate(values.length, (i) => i);
    order.sort((a, b) => values[a].compareTo(values[b]));
    final result = List<double>.filled(order.length, 0);
    var start = 0;
    while (start < order.length) {
      var end = start + 1;
      while (end < order.length && values[order[end]] == values[order[start]]) {
        end++;
      }
      final rank = (start + 1 + end) / 2;
      for (var position = start; position < end; position++) {
        result[order[position]] = rank;
      }
      start = end;
    }
    return result;
  }

  final ranksX = ranks(pairs.map((pair) => pair.$1).toList());
  final ranksY = ranks(pairs.map((pair) => pair.$2).toList());
  final n = pairs.length;
  final mean = (n + 1) / 2;
  var cross = 0.0;
  var varianceX = 0.0;
  var varianceY = 0.0;
  for (var i = 0; i < n; i++) {
    final dx = ranksX[i] - mean;
    final dy = ranksY[i] - mean;
    cross += dx * dy;
    varianceX += dx * dx;
    varianceY += dy * dy;
  }
  final denominator = sqrt(varianceX) * sqrt(varianceY);
  final value = n >= 2 && denominator != 0
      ? (cross / denominator).clamp(-1.0, 1.0)
      : null;
  String? reason;
  if (n < 2) {
    reason = 'Fewer than two complete pairs';
  } else if (denominator == 0) {
    reason = 'At least one rank sequence is constant';
  }
  return {
    'kind': value == null ? 'unavailable' : 'observed',
    'value': value,
    'reason': reason,
    'unit': 'item',
    'totalItems': x.length,
    'evaluatedItems': n,
    'excludedItems': x.length - n,
    'coverage': x.isEmpty ? null : n / x.length,
    'ranksX': ranksX,
    'ranksY': ranksY,
    'numerator': cross,
    'denominator': denominator,
    'rankSquaredDeviationX': varianceX,
    'rankSquaredDeviationY': varianceY,
  };
}

/// Kendall tau-b over complete pairs using quadratic-time pair enumeration.
Map<String, Object?> kendallTauB(List<num?> x, List<num?> y) {
  final ranked = spearmanRho(x, y);
  final n = ranked['evaluatedItems']! as int;
  if (n * (n - 1) / 2 > 9007199254740991) {
    throw ArgumentError('Pair count exceeds the safe integer range');
  }
  final ranksX = ranked['ranksX']! as List<double>;
  final ranksY = ranked['ranksY']! as List<double>;
  var concordant = 0;
  var discordant = 0;
  var tiesX = 0;
  var tiesY = 0;
  var tiesBoth = 0;
  for (var i = 0; i < n; i++) {
    for (var j = i + 1; j < n; j++) {
      final a = ranksX[i].compareTo(ranksX[j]);
      final b = ranksY[i].compareTo(ranksY[j]);
      if (a == 0 && b == 0) {
        tiesBoth++;
      } else if (a == 0) {
        tiesX++;
      } else if (b == 0) {
        tiesY++;
      } else if (a == b) {
        concordant++;
      } else {
        discordant++;
      }
    }
  }
  final numerator = concordant - discordant;
  final denominator = sqrt(concordant + discordant + tiesX) *
      sqrt(concordant + discordant + tiesY);
  final value =
      denominator != 0 ? (numerator / denominator).clamp(-1.0, 1.0) : null;
  return {
    'kind': value == null ? 'unavailable' : 'observed',
    'value': value,
    'reason':
        value == null ? 'Insufficient variation in paired observations' : null,
    'unit': 'item pair',
    'totalItems': x.length,
    'evaluatedItems': n,
    'excludedItems': x.length - n,
    'coverage': x.isEmpty ? null : n / x.length,
    'concordant': concordant,
    'discordant': discordant,
    'tiesXOnly': tiesX,
    'tiesYOnly': tiesY,
    'tiesBoth': tiesBoth,
    'numerator': numerator,
    'denominator': denominator,
  };
}

/// Paired x-y differences with 1.96-sample-SD limits of agreement.
Map<String, Object?> blandAltman(List<num?> x, List<num?> y) {
  final validated = spearmanRho(x, y);
  final n = validated['evaluatedItems']! as int;
  final points = <Map<String, double>>[];
  String? reason;
  for (var i = 0; i < x.length; i++) {
    if (x[i] == null || y[i] == null) continue;
    final a = x[i]!.toDouble();
    final b = y[i]!.toDouble();
    final difference = a - b;
    final total = a + b;
    final mean = total.isFinite ? total / 2 : a / 2 + b / 2;
    if (!difference.isFinite || !mean.isFinite) {
      reason = 'Paired differences exceed the finite numeric range';
      break;
    }
    points.add({'mean': mean, 'difference': difference});
  }
  double? bias;
  double? sd;
  double? lower;
  double? upper;
  if (reason == null && n < 2) {
    reason = 'Fewer than two complete pairs';
  } else if (reason == null) {
    var origin = points[0]['difference']!;
    var offsets = points.map((point) => point['difference']! - origin).toList();
    if (!offsets.every((offset) => offset.isFinite)) {
      origin = 0;
      offsets = points.map((point) => point['difference']!).toList();
    }
    var scale = 0.0;
    for (final offset in offsets) {
      scale = max(scale, offset.abs());
    }
    if (scale > 0) {
      var average = 0.0;
      for (final offset in offsets) {
        average += offset / scale / n;
      }
      var squared = 0.0;
      for (final offset in offsets) {
        final delta = offset / scale - average;
        squared += delta * delta;
      }
      bias = origin + average * scale;
      sd = sqrt(squared / (n - 1)) * scale;
    } else {
      bias = origin;
      sd = 0;
    }
    lower = bias - 1.96 * sd;
    upper = bias + 1.96 * sd;
    if (![bias, sd, lower, upper].every((v) => v.isFinite)) {
      reason = 'Agreement limits exceed the finite numeric range';
      bias = sd = lower = upper = null;
    }
  }
  return {
    'kind': reason == null ? 'observed' : 'unavailable',
    'value': reason == null
        ? {
            'bias': bias,
            'sampleSD': sd,
            'lowerLimit': lower,
            'upperLimit': upper,
          }
        : null,
    'reason': reason,
    'unit': 'paired measurement',
    'totalItems': x.length,
    'evaluatedItems': n,
    'excludedItems': x.length - n,
    'coverage': x.isEmpty ? null : n / x.length,
    'differenceConvention': 'x-y',
    'limitMultiplier': 1.96,
    'points': points.length == n ? points : null,
  };
}

List<int?> _exactIntegerOrder(List<String?> values) {
  final pattern = RegExp(r'^(?:0|-?[1-9][0-9]*)$');
  if (values.any(
    (v) => v != null && (pattern.firstMatch(v)?.end != v.length),
  )) {
    throw ArgumentError('Expected canonical decimal integer strings or null');
  }
  int compare(String a, String b) {
    final an = a.startsWith('-');
    final bn = b.startsWith('-');
    if (an != bn) return an ? -1 : 1;
    final aa = an ? a.substring(1) : a;
    final bb = bn ? b.substring(1) : b;
    final order = aa.length == bb.length
        ? aa.compareTo(bb)
        : aa.length.compareTo(bb.length);
    return an ? -order : order;
  }

  final ordered = values.whereType<String>().toSet().toList()..sort(compare);
  final positions = {for (var i = 0; i < ordered.length; i++) ordered[i]: i};
  return values.map((v) => v == null ? null : positions[v]!).toList();
}

/// Rank canonical decimal integer strings without binary64 input rounding.
Map<String, Object?> spearmanExactIntegers(List<String?> x, List<String?> y) =>
    spearmanRho(_exactIntegerOrder(x), _exactIntegerOrder(y));

/// Kendall tau-b for canonical decimal integer strings.
Map<String, Object?> kendallExactIntegers(List<String?> x, List<String?> y) =>
    kendallTauB(_exactIntegerOrder(x), _exactIntegerOrder(y));

List<String?> _decimalIntegerStrings(List<String?> values) {
  final pattern = RegExp(r'^-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?$');
  if (values.any((v) => v != null && pattern.firstMatch(v)?.end != v.length)) {
    throw ArgumentError('Expected plain decimal strings or null');
  }
  var scale = 0;
  for (final v in values) {
    if (v != null) {
      final parts = v.split('.');
      final length = parts.length == 2 ? parts[1].length : 0;
      if (length > scale) scale = length;
    }
  }
  return values.map((v) {
    if (v == null) return null;
    final negative = v.startsWith('-');
    final parts = (negative ? v.substring(1) : v).split('.');
    final fraction = parts.length == 2 ? parts[1] : '';
    final padded =
        parts[0] + fraction + List.filled(scale - fraction.length, '0').join();
    final trimmed = padded.replaceFirst(RegExp('^0+'), '');
    final digits = trimmed.isEmpty ? '0' : trimmed;
    return negative && digits != '0' ? '-$digits' : digits;
  }).toList();
}

/// Compute Spearman rho for plain decimal strings with exact input ordering.
Map<String, Object?> spearmanExactDecimals(List<String?> x, List<String?> y) =>
    spearmanExactIntegers(_decimalIntegerStrings(x), _decimalIntegerStrings(y));

/// Compute Kendall tau-b for plain decimal strings with exact input ordering.
Map<String, Object?> kendallExactDecimals(List<String?> x, List<String?> y) =>
    kendallExactIntegers(_decimalIntegerStrings(x), _decimalIntegerStrings(y));

/// Matched-pairs rank-biserial effect for safe integer differences.
Map<String, Object?> pairedRankBiserial(List<int> differences) {
  for (final x in differences) {
    if (x < -9007199254740991 || x > 9007199254740991) {
      throw RangeError('Differences must be safe integers');
    }
  }
  final values = differences.where((x) => x != 0).toList()
    ..sort((a, b) => a.abs().compareTo(b.abs()));
  final n = values.length;
  if (n > 94906265) {
    throw RangeError('Doubled rank sum exceeds safe integer range');
  }
  final base = <String, Object?>{
    'pairCount': differences.length,
    'nonzeroCount': n,
    'zeroCount': differences.length - n,
    'tiePolicy': 'absolute-value midranks',
    'zeroPolicy': 'exclude'
  };
  if (n == 0) {
    return {
      ...base,
      'kind': 'unavailable',
      'value': null,
      'reason': 'No nonzero differences',
      'positiveRankSumTimesTwo': 0,
      'negativeRankSumTimesTwo': 0,
      'numerator': 0,
      'denominator': 0,
      'tiedGroups': 0
    };
  }
  var pos = 0;
  var neg = 0;
  var ties = 0;
  var i = 0;
  while (i < n) {
    var j = i + 1;
    while (j < n && values[j].abs() == values[i].abs()) {
      j++;
    }
    final rank2 = i + 1 + j;
    if (j - i > 1) ties++;
    for (var k = i; k < j; k++) {
      if (values[k] > 0) {
        pos += rank2;
      } else {
        neg += rank2;
      }
    }
    i = j;
  }
  final numerator = pos - neg;
  final denominator = pos + neg;
  return {
    ...base,
    'kind': 'observed',
    'value': numerator / denominator,
    'reason': null,
    'positiveRankSumTimesTwo': pos,
    'negativeRankSumTimesTwo': neg,
    'numerator': numerator,
    'denominator': denominator,
    'tiedGroups': ties
  };
}

/// Cliff's delta for two independent samples of safe integer observations.
Map<String, Object?> cliffsDelta(List<int> first, List<int> second) {
  for (final x in [...first, ...second]) {
    if (x < -9007199254740991 || x > 9007199254740991) {
      throw RangeError('Observations must be safe integers');
    }
  }
  final n = first.length;
  final m = second.length;
  if (m > 0 && n > 9007199254740991 ~/ m) {
    throw RangeError('Pair count exceeds safe integer range');
  }
  final base = <String, Object?>{
    'firstCount': n,
    'secondCount': m,
    'orientation': 'first compared with second'
  };
  if (n == 0 || m == 0) {
    return {
      ...base,
      'kind': 'unavailable',
      'value': null,
      'reason': 'An independent sample is empty',
      'wins': 0,
      'losses': 0,
      'ties': 0,
      'numerator': 0,
      'denominator': 0
    };
  }
  final sorted = List<int>.of(second)..sort();
  var wins = 0;
  var losses = 0;
  var ties = 0;
  for (final x in first) {
    int bound(bool upper) {
      var low = 0;
      var high = m;
      while (low < high) {
        final mid = low + (high - low) ~/ 2;
        if (sorted[mid] < x || (upper && sorted[mid] == x)) {
          low = mid + 1;
        } else {
          high = mid;
        }
      }
      return low;
    }

    final low = bound(false);
    final high = bound(true);
    wins += low;
    ties += high - low;
    losses += m - high;
  }
  final numerator = wins - losses;
  final denominator = n * m;
  return {
    ...base,
    'kind': 'observed',
    'value': numerator / denominator,
    'reason': null,
    'wins': wins,
    'losses': losses,
    'ties': ties,
    'numerator': numerator,
    'denominator': denominator
  };
}
