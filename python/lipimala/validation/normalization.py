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


def reference_percentile_clip(value, reference, lower_quantile, upper_quantile):
    """Clip and scale against type-7 quantiles of a fixed training reference.

    Quantiles use h=(n-1)*p and linear interpolation between neighboring
    order statistics. The same reference and probabilities must be retained for
    held-out observations; corpus provenance remains the caller's responsibility.
    """
    if not isinstance(reference, list) or not reference:
        raise ValueError('Reference must be a nonempty list of finite numbers')
    try:
        if any(
            type(v) not in (int, float) or not math.isfinite(v)
            for v in [value, lower_quantile, upper_quantile, *reference]
        ):
            raise ValueError('Inputs must be finite numbers')
        value, lower_quantile, upper_quantile = map(float, (value, lower_quantile, upper_quantile))
        reference = sorted(map(float, reference))
    except OverflowError as exc:
        raise ValueError('Inputs must be finite numbers') from exc
    if not 0 <= lower_quantile < upper_quantile <= 1:
        raise ValueError('Quantiles must satisfy 0 <= lower < upper <= 1')

    def quantile(p):
        h = (len(reference) - 1) * p
        lo = math.floor(h)
        hi = math.ceil(h)
        fraction = h - lo
        a, b = reference[lo], reference[hi]
        if a == b:
            return a
        # Scale subnormals so weighted products do not underflow prematurely.
        if max(abs(a), abs(b)) < 2.2250738585072014e-308:
            scale = 4503599627370496.0
            return ((a * scale) * (1 - fraction) + (b * scale) * fraction) / scale
        # Weighted interpolation avoids overflowing b-a for opposite extremes.
        return a * (1 - fraction) + b * fraction

    lower = quantile(lower_quantile)
    upper = quantile(upper_quantile)
    result = reference_min_max(value, lower, upper)
    result.update(
        referenceCount=len(reference),
        lowerQuantile=lower_quantile,
        upperQuantile=upper_quantile,
        quantileMethod='type-7-linear',
    )
    return result
