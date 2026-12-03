"""Unsmoothed pointwise mutual information from a common event sample."""

import math


def pointwise_mutual_information(joint: int, x_count: int, y_count: int, total: int) -> dict:
    """Return PMI in bits; counts refer to the same declared event population."""
    counts = (joint, x_count, y_count, total)
    if any(type(n) is not int or n < 0 or n > 9007199254740991 for n in counts):
        raise ValueError('Counts must be safe nonnegative integers')
    if (
        x_count > total
        or y_count > total
        or joint > min(x_count, y_count)
        or joint < x_count - (total - y_count)
    ):
        raise ValueError('Counts do not describe a valid joint event table')
    value = math.log2(joint / x_count) - math.log2(y_count / total) if joint else None
    return {
        'kind': 'observed' if joint else 'unavailable',
        'value': value,
        'reason': None if joint else 'PMI is not finite without positive joint count',
        'jointCount': joint,
        'xCount': x_count,
        'yCount': y_count,
        'totalCount': total,
        'unit': 'bits',
        'smoothing': 'none',
    }
