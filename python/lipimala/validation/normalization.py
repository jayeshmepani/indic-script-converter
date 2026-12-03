"""Reference-based standardization; no reference statistics are inferred."""

import math


def reference_z_score(value, mean, standard_deviation):
    """Compute a z-score against caller-supplied fixed reference statistics.

    The caller is responsible for matching the reference corpus and identifying
    its provenance. A zero reference deviation produces an unavailable result.
    """
    try:
        if any(
            type(x) not in (int, float) or not math.isfinite(x)
            for x in (value, mean, standard_deviation)
        ):
            raise ValueError('Inputs must be finite numbers')
        value, mean, standard_deviation = map(float, (value, mean, standard_deviation))
    except OverflowError as exc:
        raise ValueError('Inputs must be finite numbers') from exc
    if standard_deviation < 0:
        raise ValueError('Standard deviation must be nonnegative')
    result = {
        'kind': 'unavailable',
        'value': None,
        'reason': None,
        'input': value,
        'referenceMean': mean,
        'referenceStandardDeviation': standard_deviation,
    }
    if standard_deviation == 0:
        result['reason'] = 'Reference standard deviation is zero'
        return result
    delta = value - mean
    score = (
        delta / standard_deviation
        if math.isfinite(delta)
        else value / standard_deviation - mean / standard_deviation
    )
    if not math.isfinite(score):
        result['reason'] = 'Result is outside the finite numeric range'
        return result
    result.update(kind='observed', value=score)
    return result


def reference_min_max(value, minimum, maximum):
    """Scale to [0, 1] against a fixed reference range, clipping held-out values."""
    try:
        if any(
            type(x) not in (int, float) or not math.isfinite(x) for x in (value, minimum, maximum)
        ):
            raise ValueError('Inputs must be finite numbers')
        value, minimum, maximum = map(float, (value, minimum, maximum))
    except OverflowError as exc:
        raise ValueError('Inputs must be finite numbers') from exc
    if maximum < minimum:
        raise ValueError('Reference maximum must be at least the minimum')

    clipped = max(minimum, min(value, maximum))
    # Halving both differences keeps the quotient when the range overflows.
    scale = 1 if math.isfinite(maximum - minimum) else 2
    numerator = clipped / scale - minimum / scale
    denominator = maximum / scale - minimum / scale
    return {
        'kind': 'observed' if denominator else 'unavailable',
        'value': numerator / denominator if denominator else None,
        'reason': None if denominator else 'Reference range is zero',
        'input': value,
        'referenceMinimum': minimum,
        'referenceMaximum': maximum,
        'clipped': clipped != value if denominator else None,
        'numerator': numerator,
        'denominator': denominator,
        'differenceScale': scale,
    }
