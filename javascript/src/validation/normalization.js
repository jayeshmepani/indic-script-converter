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
