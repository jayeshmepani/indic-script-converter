"""Descriptive dispersion for caller-supplied nonnegative unit lengths."""

import math

from ..text_inspection import inspect_token_statistics


def length_dispersion(lengths: list[int]) -> dict:
    """Calculate length statistics; no tokenization is performed."""
    if not isinstance(lengths, list) or any(
        type(x) is not int or x < 0 or x > 9007199254740991 for x in lengths
    ):
        raise ValueError('Lengths must be nonnegative safe integers')
    n = len(lengths)
    if n == 0:
        return {
            'kind': 'unavailable',
            'reason': 'No lengths',
            'count': 0,
            'mean': None,
            'median': None,
            'variance': None,
            'standardDeviation': None,
            'coefficientOfVariation': None,
            'histogramEntropyBits': None,
            'cvReason': 'No lengths',
        }
    origin = float(lengths[0])
    total = 0.0
    for x in lengths:
        total += float(x) - origin
    offset = total / n
    mean = origin + offset
    ordered = sorted(lengths)
    middle = n // 2
    median = (
        float(ordered[middle])
        if n % 2
        else float(ordered[middle - 1]) / 2 + float(ordered[middle]) / 2
    )
    squares = 0.0
    for x in lengths:
        delta = (float(x) - origin) - offset
        squares += delta * delta
    variance = squares / n
    sd = math.sqrt(variance)
    return {
        'kind': 'observed',
        'reason': None,
        'count': n,
        'mean': mean,
        'median': median,
        'variance': variance,
        'standardDeviation': sd,
        'coefficientOfVariation': sd / mean if mean else None,
        'histogramEntropyBits': inspect_token_statistics([str(x) for x in lengths])['entropyBits'],
        'cvReason': None if mean else 'Mean is zero',
    }
