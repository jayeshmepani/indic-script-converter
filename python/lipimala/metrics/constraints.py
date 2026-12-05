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


def constraint_information(valid: int, total: int) -> dict:
    """Return log2(total/valid) for equiprobable arrangements."""
    import math

    if (
        type(valid) is not int
        or type(total) is not int
        or valid < 0
        or total < 0
        or valid > total
        or total > 9007199254740991
    ):
        raise ValueError('Counts must be safe nonnegative integers with valid <= total')
    value = None
    status = 'unavailable' if total == 0 else 'infeasible' if valid == 0 else 'feasible'
    if valid:
        x = (total - valid) / valid
        if x <= 0.001:
            term = x
            result = 0.0
            for k in range(1, 13):
                result += term / k if k % 2 else -term / k
                term *= x
        else:
            result = math.log(1 + x)
        value = result / math.log(2)
    return {
        'kind': 'observed' if value is not None else 'unavailable',
        'value': value,
        'reason': None
        if valid
        else ('No arrangements supplied' if total == 0 else 'No valid arrangements'),
        'feasibility': status,
        'validCount': valid,
        'totalCount': total,
        'unit': 'bits',
    }
