"""Multiplicity adjustments for a caller-declared family of p-values."""

import math


def adjust_p_values(values: list[float], method: str) -> dict:
    """Adjust a complete family by Bonferroni or Benjamini-Hochberg.

    The input order is retained. Missing p-values are rejected: excluding one
    changes the family size and must be an explicit caller decision.
    """
    if not isinstance(values, list):
        raise TypeError('Expected a list of p-values')
    if method not in ('bonferroni', 'benjamini-hochberg'):
        raise ValueError('Unknown adjustment method')
    if any(type(p) not in (int, float) or p < 0 or p > 1 or not math.isfinite(p) for p in values):
        raise ValueError('p-values must be finite numbers in [0, 1]')
    n = len(values)
    if not n:
        return {
            'kind': 'unavailable',
            'value': None,
            'reason': 'Empty hypothesis family',
            'method': method,
            'familySize': 0,
        }
    if method == 'bonferroni':
        adjusted = [min(1.0, float(p) * n) for p in values]
    else:
        order = sorted(range(n), key=lambda i: (values[i], i))
        adjusted = [0.0] * n
        running = 1.0
        for rank in range(n, 0, -1):
            i = order[rank - 1]
            running = min(running, float(values[i]) * n / rank)
            adjusted[i] = running
    return {
        'kind': 'observed',
        'value': adjusted,
        'reason': None,
        'method': method,
        'familySize': n,
    }


def exact_paired_sign_flip(differences: list[int], alternative: str = 'two-sided') -> dict:
    """Enumerate directional or two-sided sign flips of integer paired differences.

    Statistical validity requires an appropriate paired randomization design or
    joint sign-exchangeability under the null; this function cannot verify it.
    """
    if alternative not in ('two-sided', 'greater', 'less'):
        raise ValueError('Unknown alternative')
    label = {
        'two-sided': 'two-sided absolute sum',
        'greater': 'greater signed sum',
        'less': 'less signed sum',
    }[alternative]
    if not isinstance(differences, list):
        raise TypeError('Expected a list of integer paired differences')
    if len(differences) > 20:
        raise ValueError('At most 20 paired differences are supported')
    if any(type(d) is not int or abs(d) > 9007199254740991 for d in differences):
        raise ValueError('Differences must be safe integers')
    if sum(abs(d) for d in differences) > 9007199254740991:
        raise ValueError('Sum of absolute differences exceeds safe integer range')
    n = len(differences)
    if not n:
        return {
            'kind': 'unavailable',
            'value': None,
            'reason': 'No paired differences',
            'pairCount': 0,
            'observedSum': None,
            'extremeCount': 0,
            'assignmentCount': 0,
            'alternative': label,
            'method': 'exact sign flips',
        }
    observed = sum(differences)
    assignments = 1 << n
    extreme = 0
    for mask in range(assignments):
        total = sum(d if (mask >> i) & 1 else -d for i, d in enumerate(differences))
        extreme += (
            abs(total) >= abs(observed)
            if alternative == 'two-sided'
            else total >= observed
            if alternative == 'greater'
            else total <= observed
        )
    return {
        'kind': 'observed',
        'value': extreme / assignments,
        'reason': None,
        'pairCount': n,
        'observedSum': observed,
        'extremeCount': extreme,
        'assignmentCount': assignments,
        'alternative': label,
        'method': 'exact sign flips',
    }
