"""Maas lexical diversity over caller-supplied tokens."""

from math import log


def maas_a_squared(tokens: list[str]) -> dict:
    """Return (ln N - ln V)/(ln N)^2 for more than one token."""
    if not isinstance(tokens, list) or any(not isinstance(x, str) for x in tokens):
        raise TypeError('Expected a list of strings')
    n, v = len(tokens), len(set(tokens))
    valid = n > 1
    log_n = log(n) if valid else None
    return {
        'kind': 'observed' if valid else 'unavailable',
        'value': (log_n - log(v)) / (log_n * log_n) if valid else None,
        'reason': None if valid else 'At least two tokens required',
        'tokenCount': n,
        'typeCount': v,
        'unit': 'caller-supplied tokens',
    }
