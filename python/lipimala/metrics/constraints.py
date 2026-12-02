"""Constraint-satisfaction metrics on caller-provided counts."""


def constraint_satisfaction(passed: int, tested: int) -> dict:
    """Return the fraction of tested constraints that passed."""
    if (
        type(passed) is not int
        or type(tested) is not int
        or passed < 0
        or tested < 0
        or passed > tested
        or tested > 9007199254740991
    ):
        raise ValueError('Counts must be safe nonnegative integers with passed <= tested')
    return {
        'kind': 'observed' if tested else 'unavailable',
        'value': passed / tested if tested else None,
        'reason': None if tested else 'No constraints tested',
        'numerator': passed,
        'denominator': tested,
        'violations': tested - passed,
        'unit': 'constraint',
    }
