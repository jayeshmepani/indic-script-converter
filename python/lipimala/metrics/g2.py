"""Likelihood-ratio G² for caller-supplied 2x2 event counts."""

import math

_MAX_TOTAL = 9007199254740991  # Largest integer exactly representable by every port.


def likelihood_ratio_g2(a: int, b: int, c: int, d: int) -> dict:
    """Evaluate the unsmoothed independence statistic, not a p-value.

    The four cells share one population. A bounded total preserves exact integer
    determinants across the supported runtimes; callers are responsible for sampling.
    """
    counts = (a, b, c, d)
    if any(type(x) is not int or x < 0 or x > _MAX_TOTAL for x in counts):
        raise ValueError('Counts must be nonnegative integers within the supported limit')
    total = sum(counts)
    if total > _MAX_TOTAL:
        raise ValueError('Table total exceeds the supported limit')
    rows = (a + b, c + d)
    cols = (a + c, b + d)
    expected = [[rows[i] * cols[j] / total for j in range(2)] for i in range(2)] if total else None
    result = {
        'kind': 'observed' if total else 'unavailable',
        'value': None,
        'reason': None if total else 'Empty table',
        'observed': [[a, b], [c, d]],
        'expected': expected,
        'rowTotals': list(rows),
        'columnTotals': list(cols),
        'totalCount': total,
        'degenerate': bool(total and (0 in rows or 0 in cols)),
        'maxTotal': _MAX_TOTAL,
    }
    if not total:
        return result
    determinant = a * d - b * c
    terms = []
    for i, obs in enumerate(counts):
        row, col = rows[i // 2], cols[i % 2]
        if not row or not col:
            continue
        e = row * col / total
        if not obs:
            terms.append(e)
            continue
        z = (determinant if i in (0, 3) else -determinant) / (row * col)
        if z <= -1:
            ratio = obs / e
            term = ratio * math.log(ratio) - ratio + 1
        elif abs(z) < 0.01:
            term, power = 0.0, z * z
            for k in range(2, 13):
                term += (1 if k % 2 == 0 else -1) * power / (k * (k - 1))
                power *= z
        else:
            term = (1 + z) * math.log1p(z) - z
        terms.append(e * term)
    result['value'] = 2 * sum(terms)
    return result
