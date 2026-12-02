"""Cosine similarity for supplied finite feature vectors."""

import math


def cosine_similarity(left: list[float], right: list[float]) -> dict:
    """Compute cosine with per-vector scaling to reduce overflow."""
    if not isinstance(left, list) or not isinstance(right, list):
        raise TypeError('Expected two lists of finite numbers')
    if len(left) != len(right):
        raise ValueError('Vector dimensions must match')
    for x in left + right:
        if type(x) not in (int, float):
            raise TypeError('Expected two lists of finite numbers')
        try:
            valid = math.isfinite(x)
        except OverflowError as error:
            raise ValueError('Vector elements must be finite binary64 numbers') from error
        if not valid:
            raise ValueError('Vector elements must be finite binary64 numbers')
    a = max((abs(x) for x in left), default=0)
    b = max((abs(x) for x in right), default=0)
    valid = a != 0 and b != 0
    dot = norm_a = norm_b = None
    if valid:
        dot = norm_a = norm_b = 0.0
        for x, y in zip(left, right, strict=True):
            xx, yy = x / a, y / b
            dot += xx * yy
            norm_a += xx * xx
            norm_b += yy * yy
    return {
        'kind': 'observed' if valid else 'unavailable',
        'value': dot / math.sqrt(norm_a * norm_b) if valid else None,
        'reason': None if valid else 'A vector has zero norm',
        'dimension': len(left),
        'scaledDot': dot,
        'scaledNormSquaredLeft': norm_a,
        'scaledNormSquaredRight': norm_b,
        'scaleLeft': a,
        'scaleRight': b,
        'unit': 'caller-supplied feature vector',
    }
