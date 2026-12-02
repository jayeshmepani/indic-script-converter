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
