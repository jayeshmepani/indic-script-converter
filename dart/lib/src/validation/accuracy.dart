Map<String, Object?> _ratio(int numerator, int denominator, String reason) => {
      'kind': denominator == 0 ? 'unavailable' : 'observed',
      'value': denominator == 0 ? null : numerator / denominator,
      'reason': denominator == 0 ? reason : null,
      'numerator': numerator,
      'denominator': denominator,
    };

/// Binary item accuracy and positive-class precision, recall, and F1.
Map<String, Object?> binaryClassificationMetrics(
    List<bool?> expected, List<bool?> predicted) {
  if (expected.length != predicted.length) {
    throw ArgumentError('Label lists must have equal length');
  }
  var tp = 0;
  var fp = 0;
  var fn = 0;
  var tn = 0;
  for (var i = 0; i < expected.length; i++) {
    final actual = expected[i];
    final guess = predicted[i];
    if (actual == null || guess == null) continue;
    if (actual && guess) {
      tp++;
    } else if (guess) {
      fp++;
    } else if (actual) {
      fn++;
    } else {
      tn++;
    }
  }
  final evaluated = tp + fp + fn + tn;
  final f1Numerator = 2 * tp;
  final f1Denominator = 2 * tp + fp + fn;
  final f1 = tp + fp == 0 || tp + fn == 0
      ? <String, Object?>{
          'kind': 'unavailable',
          'value': null,
          'reason': 'Precision or recall is unavailable',
          'numerator': f1Numerator,
          'denominator': f1Denominator
        }
      : _ratio(f1Numerator, f1Denominator, 'No positive labels or predictions');
  return {
    'unit': 'item',
    'totalItems': expected.length,
    'evaluatedItems': evaluated,
    'excludedItems': expected.length - evaluated,
    'truePositive': tp,
    'falsePositive': fp,
    'falseNegative': fn,
    'trueNegative': tn,
    'accuracy': _ratio(tp + tn, evaluated, 'No evaluable items'),
    'precision': _ratio(tp, tp + fp, 'No predicted positives'),
    'recall': _ratio(tp, tp + fn, 'No positive reference labels'),
    'f1': f1
  };
}

/// Compare unique caller-selected Unicode scalar boundary offsets.
Map<String, Object?> boundaryMetrics(List<int> reference, List<int> predicted) {
  for (final offsets in [reference, predicted]) {
    if (offsets.any((x) => x < 0 || x > 9007199254740991)) {
      throw RangeError('Offsets must be nonnegative safe integers');
    }
    if (offsets.toSet().length != offsets.length) {
      throw ArgumentError('Boundary offsets must be unique');
    }
  }
  final ref = reference.toSet();
  final pred = predicted.toSet();
  final tp = ref.intersection(pred).length;
  final fp = pred.length - tp;
  final fn = ref.length - tp;
  final f1Num = 2 * tp;
  final f1Den = 2 * tp + fp + fn;
  final f1 = pred.isEmpty || ref.isEmpty
      ? <String, Object?>{
          'kind': 'unavailable',
          'value': null,
          'reason': 'Precision or recall is unavailable',
          'numerator': f1Num,
          'denominator': f1Den
        }
      : _ratio(f1Num, f1Den, 'No boundaries');
  return {
    'unit': 'Unicode scalar boundary',
    'referenceCount': ref.length,
    'predictedCount': pred.length,
    'truePositive': tp,
    'falsePositive': fp,
    'falseNegative': fn,
    'precision': _ratio(tp, pred.length, 'No predicted boundaries'),
    'recall': _ratio(tp, ref.length, 'No reference boundaries'),
    'f1': f1
  };
}

/// Mean squared probability error for evaluable binary outcomes.
Map<String, Object?> brierScore(
    List<bool?> expected, List<num?> probabilities) {
  for (final value in probabilities) {
    if (value != null && (!value.isFinite || value < 0 || value > 1)) {
      throw RangeError(
          'Probabilities must be finite numbers in [0, 1] or null');
    }
  }
  if (expected.length != probabilities.length) {
    throw ArgumentError('Lists must have equal length');
  }
  var squaredError = 0.0;
  var evaluated = 0;
  for (var i = 0; i < expected.length; i++) {
    final actual = expected[i];
    final probability = probabilities[i];
    if (actual == null || probability == null) continue;
    final difference = probability.toDouble() - (actual ? 1.0 : 0.0);
    squaredError += difference * difference;
    evaluated++;
  }
  return {
    'kind': evaluated == 0 ? 'unavailable' : 'observed',
    'value': evaluated == 0 ? null : squaredError / evaluated,
    'reason': evaluated == 0 ? 'No evaluable items' : null,
    'numerator': squaredError,
    'denominator': evaluated,
    'totalItems': expected.length,
    'excludedItems': expected.length - evaluated,
    'unit': 'item'
  };
}

/// Compare complete patterns exactly; null pairs are excluded.
Map<String, Object?> exactPatternMatch(
    List<String?> reference, List<String?> predicted) {
  if (reference.length != predicted.length) {
    throw ArgumentError('Pattern lists must have equal length');
  }
  var evaluated = 0;
  var matches = 0;
  for (var i = 0; i < reference.length; i++) {
    if (reference[i] == null || predicted[i] == null) continue;
    evaluated++;
    if (reference[i] == predicted[i]) matches++;
  }
  return {
    ..._ratio(matches, evaluated, 'No evaluable patterns'),
    'unit': 'pattern',
    'totalItems': reference.length,
    'excludedItems': reference.length - evaluated
  };
}
