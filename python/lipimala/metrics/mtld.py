"""Measure textual lexical diversity on caller-supplied tokens."""


def mtld(tokens: list[str]) -> dict:
    """Compute mean forward/reverse MTLD at the roadmap's 0.72 threshold."""
    if not isinstance(tokens, list) or any(not isinstance(t, str) for t in tokens):
        raise TypeError('Expected a list of strings')

    def factors(sequence):
        types = set()
        size = 0
        complete = 0
        for token in sequence:
            types.add(token)
            size += 1
            if 25 * len(types) <= 18 * size:
                complete += 1
                size = 0
                types.clear()
        partial = (1 - len(types) / size) / 0.28 if size else 0.0
        return complete, partial

    forward_complete, forward_partial = factors(tokens)
    reverse_complete, reverse_partial = factors(reversed(tokens))
    forward_factors = forward_complete + forward_partial
    reverse_factors = reverse_complete + reverse_partial
    valid = forward_factors > 0 and reverse_factors > 0
    forward = len(tokens) / forward_factors if valid else None
    reverse = len(tokens) / reverse_factors if valid else None
    return {
        'kind': 'observed' if valid else 'unavailable',
        'value': (forward + reverse) / 2 if valid else None,
        'reason': None if valid else 'No factors observed',
        'tokenCount': len(tokens),
        'threshold': 0.72,
        'forwardCompleteFactors': forward_complete,
        'forwardPartialFactor': forward_partial,
        'reverseCompleteFactors': reverse_complete,
        'reversePartialFactor': reverse_partial,
        'forwardValue': forward,
        'reverseValue': reverse,
        'unit': 'caller-supplied tokens',
    }
