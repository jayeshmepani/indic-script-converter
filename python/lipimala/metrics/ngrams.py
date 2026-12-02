"""N-gram statistics over explicitly supplied string units."""


def ngram_statistics(units: list[str], n: int) -> dict:
    """Calculate distinct-n and repeat rate for overlapping n-grams."""
    if not isinstance(units, list) or any(not isinstance(unit, str) for unit in units):
        raise TypeError('Expected a list of strings')
    if type(n) is not int or n <= 0 or n > 9007199254740991:
        raise ValueError('n must be a positive safe integer')
    total = max(0, len(units) - n + 1)
    unique = len({tuple(units[i : i + n]) for i in range(total)})
    return {
        'n': n,
        'unit': 'caller-supplied string',
        'total': total,
        'unique': unique,
        'kind': 'observed' if total else 'unavailable',
        'reason': None if total else 'No n-grams available',
        'distinctN': unique / total if total else None,
        'repeatRate': 1 - unique / total if total else None,
    }
