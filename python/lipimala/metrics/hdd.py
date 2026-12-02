"""Hypergeometric lexical diversity over caller-supplied tokens."""


def hd_d(tokens: list[str], sample_size: int) -> dict:
    """Return expected type-token ratio in a sample without replacement."""
    if not isinstance(tokens, list) or any(not isinstance(x, str) for x in tokens):
        raise TypeError('Expected a list of strings')
    if type(sample_size) is not int or not 0 < sample_size <= 9007199254740991:
        raise ValueError('Sample size must be a positive safe integer')
    counts = {}
    for token in tokens:
        counts[token] = counts.get(token, 0) + 1
    n = len(tokens)
    valid = n >= sample_size
    expected = None
    if valid:
        expected = 0.0
        for frequency in counts.values():
            draws, marked = min(sample_size, frequency), max(sample_size, frequency)
            probability = 0.0
            for k in range(draws):
                probability += (1 - probability) * (marked / (n - k))
            expected += probability
    return {
        'kind': 'observed' if valid else 'unavailable',
        'value': expected / sample_size if valid else None,
        'reason': None if valid else 'Insufficient tokens for sample',
        'tokenCount': n,
        'typeCount': len(counts),
        'sampleSize': sample_size,
        'expectedTypes': expected,
        'unit': 'caller-supplied tokens',
    }
