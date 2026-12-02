import 'dart:convert';

/// Distinct-n and repeat rate over supplied string units.
Map<String, Object?> ngramStatistics(List<String> units, int n) {
  if (n <= 0 || n > 9007199254740991) {
    throw RangeError('n must be a positive safe integer');
  }
  final total = units.length < n ? 0 : units.length - n + 1;
  final seen = <String>{};
  for (var i = 0; i < total; i++) {
    seen.add(jsonEncode(units.sublist(i, i + n)));
  }
  final unique = seen.length;
  return {
    'n': n,
    'unit': 'caller-supplied string',
    'total': total,
    'unique': unique,
    'kind': total == 0 ? 'unavailable' : 'observed',
    'reason': total == 0 ? 'No n-grams available' : null,
    'distinctN': total == 0 ? null : unique / total,
    'repeatRate': total == 0 ? null : 1 - unique / total,
  };
}

/// Novelty of generated n-grams compared with an explicit reference.
Map<String, Object?> ngramNovelty(
    List<String> generated, List<String> reference, int n) {
  if (n <= 0 || n > 9007199254740991) {
    throw RangeError('n must be a positive safe integer');
  }
  final total = generated.length < n ? 0 : generated.length - n + 1;
  final referenceTotal = reference.length < n ? 0 : reference.length - n + 1;
  final reason = total == 0
      ? 'No generated n-grams available'
      : referenceTotal == 0
          ? 'No reference n-grams available'
          : null;
  var novelCount = 0;
  if (reason == null) {
    final seen = <String>{};
    for (var i = 0; i < referenceTotal; i++) {
      seen.add(jsonEncode(reference.sublist(i, i + n)));
    }
    for (var i = 0; i < total; i++) {
      if (!seen.contains(jsonEncode(generated.sublist(i, i + n)))) {
        novelCount++;
      }
    }
  }
  return {
    'n': n,
    'unit': 'caller-supplied string',
    'kind': reason == null ? 'observed' : 'unavailable',
    'reason': reason,
    'numerator': reason == null ? novelCount : null,
    'denominator': total,
    'referenceNgramCount': referenceTotal,
    'value': reason == null ? novelCount / total : null
  };
}

/// Single-reference clipped n-gram recall over supplied units.
Map<String, Object?> rougeN(
    List<String> candidate, List<String> reference, int n) {
  if (n <= 0 || n > 9007199254740991) {
    throw RangeError('n must be a positive safe integer');
  }
  final candidateCount = candidate.length < n ? 0 : candidate.length - n + 1;
  final referenceCount = reference.length < n ? 0 : reference.length - n + 1;
  Map<String, int> counts(List<String> units, int total) {
    final result = <String, int>{};
    for (var i = 0; i < total; i++) {
      final key = jsonEncode(units.sublist(i, i + n));
      result[key] = (result[key] ?? 0) + 1;
    }
    return result;
  }

  final c = counts(candidate, candidateCount);
  final ref = counts(reference, referenceCount);
  var overlap = 0;
  for (final entry in ref.entries) {
    final x = c[entry.key] ?? 0;
    overlap += x < entry.value ? x : entry.value;
  }
  return {
    'kind': referenceCount == 0 ? 'unavailable' : 'observed',
    'value': referenceCount == 0 ? null : overlap / referenceCount,
    'reason': referenceCount == 0 ? 'No reference n-grams available' : null,
    'n': n,
    'unit': 'caller-supplied string',
    'numerator': overlap,
    'denominator': referenceCount,
    'candidateNgramCount': candidateCount
  };
}

/// Single-reference clipped n-gram precision, recall and F1.
Map<String, Object?> rougeNScores(
    List<String> candidate, List<String> reference, int n) {
  final base = rougeN(candidate, reference, n);
  final overlap = base['numerator']! as int;
  final candidateCount = base['candidateNgramCount']! as int;
  final referenceCount = base['denominator']! as int;
  Map<String, Object?> measure(int numerator, int denominator, String reason) =>
      {
        'kind': denominator == 0 ? 'unavailable' : 'observed',
        'value': denominator == 0 ? null : numerator / denominator,
        'reason': denominator == 0 ? reason : null,
        'numerator': numerator,
        'denominator': denominator
      };
  final precision =
      measure(overlap, candidateCount, 'No candidate n-grams available');
  final recall =
      measure(overlap, referenceCount, 'No reference n-grams available');
  final f1 = measure(
      2 * overlap, candidateCount + referenceCount, 'No n-grams available');
  if (candidateCount == 0 || referenceCount == 0) {
    f1['kind'] = 'unavailable';
    f1['value'] = null;
    f1['reason'] = 'Precision or recall is unavailable';
  }
  return {
    'n': n,
    'unit': 'caller-supplied string',
    'overlapCount': overlap,
    'candidateNgramCount': candidateCount,
    'referenceNgramCount': referenceCount,
    'precision': precision,
    'recall': recall,
    'f1': f1
  };
}

/// Best pairwise ROUGE-N recall; every reference must be evaluable.
Map<String, Object?> rougeNBestReference(
    List<String> candidate, List<List<String>> references, int n) {
  rougeN(candidate, [], n);
  final scores = references.map((ref) => rougeN(candidate, ref, n)).toList();
  final evaluated = scores.where((score) => score['kind'] == 'observed').length;
  final reason = scores.isEmpty
      ? 'No references supplied'
      : evaluated < scores.length
          ? 'Reference n-grams unavailable'
          : null;
  double? value;
  List<int>? indices;
  if (reason == null) {
    var best = (scores.first['value']! as num).toDouble();
    for (final score in scores.skip(1)) {
      final x = (score['value']! as num).toDouble();
      if (x > best) best = x;
    }
    value = best;
    indices = [];
    for (var i = 0; i < scores.length; i++) {
      if (scores[i]['value'] == value) indices.add(i);
    }
  }
  return {
    'kind': reason == null ? 'observed' : 'unavailable',
    'value': value,
    'reason': reason,
    'n': n,
    'unit': 'caller-supplied string',
    'policy': 'maximum-pairwise-recall',
    'referenceCount': scores.length,
    'evaluatedReferenceCount': evaluated,
    'bestReferenceIndices': indices,
    'pairwise': scores
  };
}

/// Pooled-reference ROUGE-N recall over fully evaluable references.
Map<String, Object?> rougeNPooledRecall(
    List<String> candidate, List<List<String>> references, int n) {
  final base = rougeNBestReference(candidate, references, n);
  final scores = base['pairwise']! as List<Map<String, Object?>>;
  var numerator = 0;
  var denominator = 0;
  for (final score in scores) {
    numerator += score['numerator']! as int;
    denominator += score['denominator']! as int;
  }
  return {
    'kind': base['kind'],
    'value': base['kind'] == 'observed' ? numerator / denominator : null,
    'reason': base['reason'],
    'n': n,
    'unit': 'caller-supplied string',
    'policy': 'pooled-reference-recall',
    'numerator': numerator,
    'denominator': denominator,
    'referenceCount': base['referenceCount'],
    'evaluatedReferenceCount': base['evaluatedReferenceCount'],
    'pairwise': scores
  };
}

/// Mean of leave-one-reference-out best pairwise ROUGE-N recalls.
Map<String, Object?> rougeNJackknifeRecall(
    List<String> candidate, List<List<String>> references, int n) {
  final base = rougeNBestReference(candidate, references, n);
  final scores = base['pairwise']! as List<Map<String, Object?>>;
  final reason = base['reason'] ??
      (scores.length < 2 ? 'At least two references required' : null);
  List<double>? leaveOneOut;
  double? value;
  if (reason == null) {
    var first = -1.0;
    var second = -1.0;
    var bestIndex = -1;
    for (var i = 0; i < scores.length; i++) {
      final x = (scores[i]['value']! as num).toDouble();
      if (x >= first) {
        second = first;
        first = x;
        bestIndex = i;
      } else if (x > second) {
        second = x;
      }
    }
    leaveOneOut = List<double>.generate(
        scores.length, (i) => i == bestIndex ? second : first);
    var total = 0.0;
    for (final x in leaveOneOut) {
      total += x;
    }
    value = total / scores.length;
  }
  return {
    'kind': reason == null ? 'observed' : 'unavailable',
    'value': value,
    'reason': reason,
    'n': n,
    'unit': 'caller-supplied string',
    'policy': 'jackknife-mean-best-pairwise-recall',
    'referenceCount': base['referenceCount'],
    'evaluatedReferenceCount': base['evaluatedReferenceCount'],
    'leaveOneOutScores': leaveOneOut,
    'pairwise': scores
  };
}
