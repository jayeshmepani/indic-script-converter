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


def conditional_entropy(counts: list[list[int]]) -> dict:
    """H(Y|X) in bits for a rectangular X-by-Y joint-count table."""
    if not isinstance(counts, list) or any(not isinstance(row, list) for row in counts):
        raise ValueError('Counts must be a rectangular list of rows')
    width = len(counts[0]) if counts else 0
    if any(len(row) != width for row in counts):
        raise ValueError('Counts must be rectangular')
    total = 0
    row_totals = []
    for row in counts:
        row_total = 0
        for n in row:
            if type(n) is not int or n < 0 or n > 9007199254740991 - total:
                raise ValueError('Counts must be nonnegative safe integers with a safe total')
            total += n
            row_total += n
        row_totals.append(row_total)
    value = (
        sum(
            -(n / total) * math.log2(n / row_total)
            for row, row_total in zip(counts, row_totals, strict=True)
            for n in row
            if n
        )
        if total
        else None
    )
    return {
        'kind': 'observed' if total else 'unavailable',
        'value': value,
        'reason': None if total else 'Joint sample is empty',
        'totalCount': total,
        'rowTotals': row_totals,
        'unit': 'bits',
        'smoothing': 'none',
    }
