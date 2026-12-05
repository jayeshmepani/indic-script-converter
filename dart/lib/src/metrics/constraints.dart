import 'dart:math' as math;

/// Fraction of caller-supplied tested constraints that passed.
Map<String, Object?> constraintSatisfaction(int passed, int tested) {
  if (passed < 0 ||
      tested < 0 ||
      passed > tested ||
      tested > 9007199254740991) {
    throw RangeError(
        'Counts must be safe nonnegative integers with passed <= tested');
  }
  return {
    'kind': tested == 0 ? 'unavailable' : 'observed',
    'value': tested == 0 ? null : passed / tested,
    'reason': tested == 0 ? 'No constraints tested' : null,
    'numerator': passed,
    'denominator': tested,
    'violations': tested - passed,
    'unit': 'constraint',
  };
}

/// Information in bits from caller-supplied equiprobable arrangement counts.
Map<String, Object?> constraintInformation(int valid, int total) {
  if (valid < 0 || total < 0 || valid > total || total > 9007199254740991) {
    throw RangeError(
        'Counts must be safe nonnegative integers with valid <= total');
  }
  double? value;
  if (valid > 0) {
    final x = (total - valid) / valid;
    var result = 0.0;
    if (x <= 0.001) {
      var term = x;
      for (var k = 1; k <= 12; k++) {
        result += k.isOdd ? term / k : -term / k;
        term *= x;
      }
    } else {
      result = math.log(1 + x);
    }
    value = result / math.ln2;
  }
  return {
    'kind': value == null ? 'unavailable' : 'observed',
    'value': value,
    'reason': valid > 0
        ? null
        : total > 0
            ? 'No valid arrangements'
            : 'No arrangements supplied',
    'feasibility': total == 0
        ? 'unavailable'
        : valid == 0
            ? 'infeasible'
            : 'feasible',
    'validCount': valid,
    'totalCount': total,
    'unit': 'bits'
  };
}
