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
