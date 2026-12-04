import 'dart:math' as math;

import '../../text_inspection.dart';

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

/// Mutual information I(X;Y) = H(Y) - H(Y|X) for joint counts.
Map<String, Object?> mutualInformation(List<List<int>> counts) {
  final report = conditionalEntropy(counts);
  final total = report['totalCount']! as int;
  final columns = List<int>.filled(counts.isEmpty ? 0 : counts.first.length, 0);
  for (final row in counts) {
    for (var i = 0; i < row.length; i++) {
      columns[i] += row[i];
    }
  }
  double? entropy;
  if (total > 0) {
    entropy = 0;
    for (final n in columns) {
      if (n > 0) {
        entropy = entropy! - (n / total) * math.log(n / total) / math.ln2;
      }
    }
  }
  return {
    'kind': report['kind'],
    'value': total > 0 ? entropy! - (report['value']! as double) : null,
    'reason': report['reason'],
    'totalCount': total,
    'rowTotals': report['rowTotals'],
    'columnTotals': columns,
    'entropyY': entropy,
    'conditionalEntropyYGivenX': report['value'],
    'unit': 'bits',
    'smoothing': 'none'
  };
}

/// Jensen–Shannon divergence of two empirical distributions, in bits.
Map<String, Object?> jensenShannonDivergence(
    List<int> pCounts, List<int> qCounts) {
  final report = conditionalEntropy([pCounts, qCounts]);
  final totals = report['rowTotals']! as List<int>;
  final pTotal = totals[0];
  final qTotal = totals[1];
  double? hp;
  double? hq;
  double? hm;
  double? value;
  if (pTotal > 0 && qTotal > 0) {
    final p = pCounts.map((n) => n / pTotal).toList();
    final q = qCounts.map((n) => n / qTotal).toList();
    double entropy(List<double> values) {
      var sum = 0.0;
      for (final x in values) {
        if (x > 0) {
          sum -= x * math.log(x) / math.ln2;
        }
      }
      return sum;
    }

    hp = entropy(p);
    hq = entropy(q);
    hm = entropy(List.generate(p.length, (i) => (p[i] + q[i]) / 2));
    value = hm - (hp + hq) / 2;
  }
  return {
    'kind': value == null ? 'unavailable' : 'observed',
    'reason': value == null ? 'Both samples require positive evidence' : null,
    'value': value,
    'pCounts': pCounts,
    'qCounts': qCounts,
    'pTotal': pTotal,
    'qTotal': qTotal,
    'entropyP': hp,
    'entropyQ': hq,
    'entropyMixture': hm,
    'unit': 'bits',
    'smoothing': 'none'
  };
}

/// Surprisal and perplexity for caller-supplied conditional probabilities.
Map<String, Object?> surprisalPerplexity(List<num> probabilities) {
  if (probabilities.any((p) => !p.isFinite || p < 0 || p > 1)) {
    throw RangeError('Probabilities must be finite numbers in [0, 1]');
  }
  final values =
      probabilities.map((p) => p > 0 ? -math.log(p) / math.ln2 : null).toList();
  final zeros = probabilities.where((p) => p == 0).length;
  double? value;
  var reason =
      probabilities.isEmpty ? 'No conditional probabilities supplied' : null;
  if (zeros > 0) {
    reason = 'Zero probability implies infinite perplexity';
  } else if (probabilities.isNotEmpty) {
    var sum = 0.0;
    for (final p in probabilities) {
      sum -= math.log(p) / probabilities.length;
    }
    value = math.exp(sum);
    if (!value.isFinite) {
      value = null;
      reason = 'Perplexity exceeds the finite numeric range';
    }
  }
  return {
    'kind': value == null ? 'unavailable' : 'observed',
    'value': value,
    'reason': reason,
    'surprisalBits': values,
    'count': probabilities.length,
    'zeroProbabilityCount': zeros,
    'probabilities': probabilities
  };
}

/// First-order transition entropy from a square state-by-state count matrix.
Map<String, Object?> transitionEntropy(List<List<int>> counts) {
  final report = conditionalEntropy(counts);
  if (counts.any((row) => row.length != counts.length)) {
    throw RangeError('Transition-count matrix must be square');
  }
  final total = report['totalCount']! as int;
  final rows = report['rowTotals']! as List<int>;
  return {
    'kind': report['kind'],
    'value': report['value'],
    'reason': total > 0 ? null : 'No transitions supplied',
    'totalCount': total,
    'rowTotals': rows,
    'counts': counts,
    'startProportions': rows.map((n) => total > 0 ? n / total : null).toList(),
    'transitionProbabilities': List.generate(counts.length,
        (i) => counts[i].map((n) => rows[i] > 0 ? n / rows[i] : null).toList()),
    'unit': 'bits per transition',
    'smoothing': 'none'
  };
}

/// Count directed adjacent transitions in a caller-supplied state sequence.
Map<String, Object?> transitionEntropyFromStates(List<String> units) {
  if (units
      .any((u) => inspectUnicodeScalars(u)['scalarStatus'] != 'observed')) {
    throw ArgumentError('States must contain valid Unicode scalars');
  }
  final total = units.isEmpty ? 0 : units.length - 1;
  if (total > 9007199254740991) {
    throw RangeError('Transition count exceeds the safe integer limit');
  }
  final ids = <String, int>{};
  final states = <Map<String, Object?>>[];
  final edges = <(int, int), Map<String, int>>{};
  int? previous;
  for (final unit in units) {
    final current = ids.putIfAbsent(unit, () {
      states.add({'id': states.length, 'unit': unit, 'outgoingCount': 0});
      return states.length - 1;
    });
    if (previous != null) {
      states[previous]['outgoingCount'] =
          (states[previous]['outgoingCount']! as int) + 1;
      final edge = edges.putIfAbsent((previous, current),
          () => {'source': previous!, 'target': current, 'count': 0});
      edge['count'] = edge['count']! + 1;
    }
    previous = current;
  }
  var value = total > 0 ? 0.0 : null;
  final outputEdges = <Map<String, Object>>[];
  for (final edge in edges.values) {
    final count = edge['count']!;
    final probability =
        count / (states[edge['source']!]['outgoingCount']! as int);
    outputEdges.add({...edge, 'probability': probability});
    value = value! - (count / total) * (math.log(probability) / math.ln2);
  }
  for (final state in states) {
    state['startProportion'] =
        total > 0 ? (state['outgoingCount']! as int) / total : null;
  }
  return {
    'kind': total > 0 ? 'observed' : 'unavailable',
    'value': value,
    'reason': total > 0 ? null : 'No transitions supplied',
    'unitCount': units.length,
    'totalCount': total,
    'states': states,
    'edges': outputEdges,
    'unit': 'bits per transition',
    'smoothing': 'none'
  };
}

/// Additive smoothing of caller-supplied nonnegative cue weights.
Map<String, Object?> smoothedDistribution(List<num> weights, num alpha) {
  if (!alpha.isFinite ||
      alpha < 0 ||
      weights.any((x) => !x.isFinite || x < 0)) {
    throw ArgumentError('Weights and alpha must be finite nonnegative numbers');
  }
  var evidenceScale = 0.0;
  for (final x in weights) {
    evidenceScale = math.max(evidenceScale, x.toDouble());
  }
  var evidenceSum = 0.0;
  if (evidenceScale > 0) {
    for (final x in weights) {
      evidenceSum += x / evidenceScale;
    }
  }
  final scale = math.max(evidenceScale, alpha.toDouble());
  final probabilities = List<double?>.filled(weights.length, null);
  final underflow = <int>[];
  double? denominator;
  var reason = evidenceScale > 0 ? null : 'No cue evidence';
  if (evidenceScale > 0) {
    final nums = weights.map((x) {
      final adjusted = x.toDouble() + alpha.toDouble();
      return adjusted.isFinite ? adjusted / scale : x / scale + alpha / scale;
    }).toList();
    denominator = nums.fold<double>(0, (a, b) => a + b);
    for (var i = 0; i < nums.length; i++) {
      final p = nums[i] / denominator;
      if (p == 0 && (weights[i] > 0 || alpha > 0)) {
        underflow.add(i);
      } else {
        probabilities[i] = p;
      }
    }
    if (underflow.isNotEmpty) {
      reason = 'Positive probabilities underflow binary64';
    }
  }
  return {
    'kind': reason == null ? 'observed' : 'unavailable',
    'reason': reason,
    'probabilities': probabilities,
    'underflowIndices': underflow,
    'weights': weights,
    'alpha': alpha,
    'classCount': weights.length,
    'evidenceScale': evidenceScale,
    'scaledEvidenceTotal': evidenceSum,
    'normalizationScale': scale,
    'scaledDenominator': denominator,
    'unit': 'probability'
  };
}
