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
