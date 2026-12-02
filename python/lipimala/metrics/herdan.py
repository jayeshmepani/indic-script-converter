"""Herdan's logarithmic diversity over caller-supplied tokens."""

from math import log


def herdan_c(tokens: list[str]) -> dict:
    """Return ln(types)/ln(tokens), defined only for more than one token."""
    if not isinstance(tokens, list) or any(not isinstance(x, str) for x in tokens):
        raise TypeError('Expected a list of strings')
    n, v = len(tokens), len(set(tokens))
    valid = n > 1
    return {
        'kind': 'observed' if valid else 'unavailable',
        'value': log(v) / log(n) if valid else None,
        'reason': None if valid else 'At least two tokens required',
        'tokenCount': n,
        'typeCount': v,
        'unit': 'caller-supplied tokens',
    }
