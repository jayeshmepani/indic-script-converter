/** Standardize against caller-supplied fixed reference statistics. */
export function referenceZScore(value, mean, standardDeviation) {
    if (
        [value, mean, standardDeviation].some((x) => typeof x !== 'number' || !Number.isFinite(x))
    ) {
        throw new RangeError('Inputs must be finite numbers');
    }
    if (standardDeviation < 0) throw new RangeError('Standard deviation must be nonnegative');
    const result = {
        kind: 'unavailable',
        value: null,
        reason: null,
        input: value,
        referenceMean: mean,
        referenceStandardDeviation: standardDeviation,
    };
    if (standardDeviation === 0) {
        result.reason = 'Reference standard deviation is zero';
        return result;
    }
    const delta = value - mean;
    const score = Number.isFinite(delta)
        ? delta / standardDeviation
        : value / standardDeviation - mean / standardDeviation;
    if (!Number.isFinite(score)) {
        result.reason = 'Result is outside the finite numeric range';
        return result;
    }
    result.kind = 'observed';
    result.value = score;
    return result;
}
export const reference_z_score = referenceZScore;

/** Scale to [0, 1] against a fixed reference range, clipping held-out values. */
export function referenceMinMax(value, minimum, maximum) {
    if ([value, minimum, maximum].some((x) => !Number.isFinite(x))) {
        throw new RangeError('Inputs must be finite numbers');
    }
    if (maximum < minimum) throw new RangeError('Reference maximum must be at least the minimum');

    const clipped = Math.max(minimum, Math.min(value, maximum));
    const scale = Number.isFinite(maximum - minimum) ? 1 : 2;
    const numerator = clipped / scale - minimum / scale;
    const denominator = maximum / scale - minimum / scale;
    return {
        kind: denominator ? 'observed' : 'unavailable',
        value: denominator ? numerator / denominator : null,
        reason: denominator ? null : 'Reference range is zero',
        input: value,
        referenceMinimum: minimum,
        referenceMaximum: maximum,
        clipped: denominator ? clipped !== value : null,
        numerator,
        denominator,
        differenceScale: scale,
    };
}

export const reference_min_max = referenceMinMax;

/** Scale against type-7 quantiles of a fixed training reference. */
export function referencePercentileClip(value, reference, lowerQuantile, upperQuantile) {
    if (!Array.isArray(reference) || reference.length === 0) {
        throw new RangeError('Reference must be a nonempty list of finite numbers');
    }
    if (
        [value, lowerQuantile, upperQuantile, ...reference].some(
            (v) => typeof v !== 'number' || !Number.isFinite(v),
        )
    ) {
        throw new RangeError('Inputs must be finite numbers');
    }
    if (!(lowerQuantile >= 0 && lowerQuantile < upperQuantile && upperQuantile <= 1)) {
        throw new RangeError('Quantiles must satisfy 0 <= lower < upper <= 1');
    }
    const ordered = [...reference].sort((a, b) => a - b);
    function quantile(p) {
        const h = (ordered.length - 1) * p;
        const lo = Math.floor(h),
            hi = Math.ceil(h),
            fraction = h - lo;
        if (ordered[lo] === ordered[hi]) return ordered[lo];
        if (Math.max(Math.abs(ordered[lo]), Math.abs(ordered[hi])) < 2.2250738585072014e-308) {
            const scale = 4503599627370496;
            return (ordered[lo] * scale * (1 - fraction) + ordered[hi] * scale * fraction) / scale;
        }
        return ordered[lo] * (1 - fraction) + ordered[hi] * fraction;
    }
    return {
        ...referenceMinMax(value, quantile(lowerQuantile), quantile(upperQuantile)),
        referenceCount: ordered.length,
        lowerQuantile,
        upperQuantile,
        quantileMethod: 'type-7-linear',
    };
}
export const reference_percentile_clip = referencePercentileClip;
