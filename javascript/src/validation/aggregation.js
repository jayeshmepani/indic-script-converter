const kinds = ['observed', 'N/A', 'unavailable', 'uncertain'];

/** Weight caller-supplied [0, 1] utilities at 70% applicable weight coverage. */
export function aggregateFeatureUtilities(features, mandatoryConstraints = []) {
    if (!Array.isArray(features) || !Array.isArray(mandatoryConstraints)) {
        throw new TypeError('Expected arrays of features and mandatory constraint states');
    }
    const blocked = [];
    for (const [i, kind] of mandatoryConstraints.entries()) {
        if (!kinds.includes(kind)) throw new RangeError('Unknown mandatory constraint state');
        if (kind !== 'observed') blocked.push(i);
    }
    const applicable = [];
    let total = 0;
    let largest = 0;
    for (const feature of features) {
        if (
            !feature ||
            typeof feature !== 'object' ||
            !['kind', 'weight', 'value'].every((key) => Object.hasOwn(feature, key))
        ) {
            throw new TypeError('Features require kind, weight and value');
        }
        const { kind, weight, value } = feature;
        if (!kinds.includes(kind)) throw new RangeError('Unknown feature state');
        if (!Number.isFinite(weight) || weight < 0) {
            throw new RangeError('Weights must be finite nonnegative numbers');
        }
        if (kind === 'observed') {
            if (!Number.isFinite(value) || value < 0 || value > 1) {
                throw new RangeError('Observed utilities must be numbers in [0, 1]');
            }
        } else if (value !== null) {
            throw new RangeError('Missing utilities must have a null value');
        }
        if (kind !== 'N/A') {
            applicable.push({ weight, value });
            total += weight;
            largest = Math.max(largest, weight);
        }
    }
    const minNormal = 2 ** -1022;
    const weightScale =
        largest > 0 && (!Number.isFinite(total) || largest < minNormal) ? largest : 1;
    let applicableWeight = 0;
    let observedWeight = 0;
    let numerator = 0;
    for (const { weight, value } of applicable) {
        const scaledWeight = weight / weightScale;
        applicableWeight += scaledWeight;
        if (value !== null) {
            observedWeight += scaledWeight;
            numerator += scaledWeight * value;
        }
    }
    const coverage = applicableWeight > 0 ? observedWeight / applicableWeight : null;
    let reason = null;
    if (blocked.length) reason = 'Mandatory constraints could not be evaluated';
    else if (coverage === null) reason = 'No positive applicable weight';
    else if (coverage < 0.7) reason = 'Observed weight coverage is below 70%';
    return {
        kind: reason === null ? 'observed' : 'unavailable',
        value: reason === null ? numerator / observedWeight : null,
        reason,
        coverage,
        numerator,
        observedWeight,
        applicableWeight,
        weightScale,
        unevaluatedMandatoryIndices: blocked,
    };
}

export const aggregate_feature_utilities = aggregateFeatureUtilities;
