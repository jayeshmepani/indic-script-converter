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
