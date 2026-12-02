import { inspectTokenStatistics } from '../text-inspection.js';

/** Describe caller-supplied nonnegative integer lengths. */
export function lengthDispersion(lengths) {
    if (
        !Array.isArray(lengths) ||
        Array.from(lengths).some((x) => !Number.isSafeInteger(x) || x < 0)
    ) {
        throw new RangeError('Lengths must be nonnegative safe integers');
    }
    const n = lengths.length;
    if (!n) {
        return {
            kind: 'unavailable',
            reason: 'No lengths',
            count: 0,
            mean: null,
            median: null,
            variance: null,
            standardDeviation: null,
            coefficientOfVariation: null,
            histogramEntropyBits: null,
            cvReason: 'No lengths',
        };
    }
    const origin = lengths[0];
    let total = 0;
    for (const x of lengths) total += x - origin;
    const offset = total / n;
    const mean = origin + offset;
    const ordered = [...lengths].sort((a, b) => a - b);
    const middle = Math.floor(n / 2);
    const median = n % 2 ? ordered[middle] : ordered[middle - 1] / 2 + ordered[middle] / 2;
    let squares = 0;
    for (const x of lengths) {
        const delta = x - origin - offset;
        squares += delta * delta;
    }
    const variance = squares / n,
        sd = Math.sqrt(variance);
    return {
        kind: 'observed',
        reason: null,
        count: n,
        mean,
        median,
        variance,
        standardDeviation: sd,
        coefficientOfVariation: mean ? sd / mean : null,
        histogramEntropyBits: inspectTokenStatistics(lengths.map(String)).entropyBits,
        cvReason: mean ? null : 'Mean is zero',
    };
}
export const length_dispersion = lengthDispersion;
