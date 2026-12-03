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
