"""Honoré's lexical diversity over caller-supplied tokens."""

from math import log


def honore_r(tokens: list[str]) -> dict:
    """Return 100 ln(N)/(1 - V1/V), when the denominator is nonzero."""
    if not isinstance(tokens, list) or any(not isinstance(x, str) for x in tokens):
        raise TypeError('Expected a list of strings')
    counts = {}
    for token in tokens:
        counts[token] = counts.get(token, 0) + 1
    n, v = len(tokens), len(counts)
    v1 = sum(count == 1 for count in counts.values())
    valid = v > 0 and v1 < v
    return {
        'kind': 'observed' if valid else 'unavailable',
        'value': 100 * log(n) / (1 - v1 / v) if valid else None,
        'reason': None if valid else 'At least one repeated type required',
        'tokenCount': n,
        'typeCount': v,
        'hapaxCount': v1,
        'unit': 'caller-supplied tokens',
    }
