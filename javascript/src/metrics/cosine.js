/** Average finite vectors with nonnegative caller-supplied weights. */
export function weightedMeanVector(vectors, weights) {
    if (
        !Array.isArray(vectors) ||
        !Array.isArray(weights) ||
        vectors.length !== weights.length ||
        Array.from(vectors).some((v) => !Array.isArray(v))
    ) {
        throw new RangeError('Expected equally sized vector and weight lists');
    }
    const dimension = vectors.length ? vectors[0].length : 0;
    if (vectors.some((row) => row.length !== dimension)) {
        throw new RangeError('Vector dimensions must match');
    }
    if (
        [...weights, ...vectors.flatMap((row) => Array.from(row))].some(
            (x) => typeof x !== 'number' || !Number.isFinite(x),
        ) ||
        weights.some((w) => w < 0)
    ) {
        throw new RangeError('Values must be finite and weights nonnegative');
    }
    let scale = 0;
    for (const weight of weights) scale = Math.max(scale, weight);
    const scaledWeightSum = scale ? weights.reduce((sum, w) => sum + w / scale, 0) : 0;
    const dimensionScales = [],
        scaledNumerators = [];
    let value = null,
        reason = !scale ? 'No positive weight' : !dimension ? 'No vector dimensions' : null;
    if (reason === null && weights.some((w) => w > 0 && w / scale === 0)) {
        reason = 'Scaled nonzero contribution underflows binary64';
    }
    if (reason === null) {
        value = [];
        for (let j = 0; j < dimension; j++) {
            let valueScale = 0,
                numerator = 0,
                correction = 0;
            vectors.forEach((row, i) => {
                if (weights[i]) valueScale = Math.max(valueScale, Math.abs(row[j]));
            });
            if (valueScale) {
                for (let i = 0; i < vectors.length; i++) {
                    const row = vectors[i];
                    if (weights[i] && row[j]) {
                        const term = (weights[i] / scale) * (row[j] / valueScale);
                        if (term === 0) reason = 'Scaled nonzero contribution underflows binary64';
                        const updated = numerator + term;
                        correction +=
                            Math.abs(numerator) >= Math.abs(term)
                                ? numerator - updated + term
                                : term - updated + numerator;
                        numerator = updated;
                    }
                }
            }
            numerator += correction;
            const mean = (numerator / scaledWeightSum) * valueScale;
            if (reason !== null || (numerator !== 0 && mean === 0)) {
                reason = 'Scaled nonzero contribution underflows binary64';
                value = null;
                break;
            }
            value.push(mean);
            dimensionScales.push(valueScale);
            scaledNumerators.push(numerator);
        }
        if (value !== null && value.some((x) => !Number.isFinite(x))) {
            value = null;
            reason = 'Computed result exceeds finite binary64 range';
        }
    }
    return {
        kind: reason === null ? 'observed' : 'unavailable',
        reason,
        value,
        vectorCount: vectors.length,
        dimension,
        weights,
        weightScale: scale,
        scaledWeightSum,
        dimensionScales,
        scaledNumerators,
        unit: 'caller-supplied feature vector',
    };
}
export const weighted_mean_vector = weightedMeanVector;

/** Cosine similarity for caller-supplied finite feature vectors. */
export function cosineSimilarity(left, right) {
    if (
        !Array.isArray(left) ||
        !Array.isArray(right) ||
        [...left, ...right].some((x) => typeof x !== 'number')
    ) {
        throw new TypeError('Expected two arrays of finite numbers');
    }
    if (left.length !== right.length) {
        throw new RangeError('Vector dimensions must match');
    }
    if ([...left, ...right].some((x) => !Number.isFinite(x))) {
        throw new RangeError('Vector elements must be finite binary64 numbers');
    }
    let a = 0;
    let b = 0;
    for (let i = 0; i < left.length; i += 1) {
        a = Math.max(a, Math.abs(left[i]));
        b = Math.max(b, Math.abs(right[i]));
    }
    const valid = a !== 0 && b !== 0;
    let dot = null;
    let na = null;
    let nb = null;
    if (valid) {
        dot = 0;
        na = 0;
        nb = 0;
        for (let i = 0; i < left.length; i += 1) {
            const x = left[i] / a;
            const y = right[i] / b;
            dot += x * y;
            na += x * x;
            nb += y * y;
        }
    }
    return {
        kind: valid ? 'observed' : 'unavailable',
        value: valid ? dot / Math.sqrt(na * nb) : null,
        reason: valid ? null : 'A vector has zero norm',
        dimension: left.length,
        scaledDot: dot,
        scaledNormSquaredLeft: na,
        scaledNormSquaredRight: nb,
        scaleLeft: a,
        scaleRight: b,
        unit: 'caller-supplied feature vector',
    };
}
export const cosine_similarity = cosineSimilarity;

/** Maximum cosine, raw comparator distance and bounded novelty. */
export function comparatorNovelty(target, comparators) {
    if (!Array.isArray(comparators)) {
        throw new TypeError('Expected an array of comparator vectors');
    }
    const targetStatus = cosineSimilarity(target, target);
    const comparisons = Array.from(comparators, (vector) => cosineSimilarity(target, vector));
    const reason = !comparisons.length
        ? 'No comparator vectors supplied'
        : targetStatus.kind !== 'observed' || comparisons.some((pair) => pair.kind !== 'observed')
          ? 'A vector has zero norm'
          : null;
    let maximum = null;
    if (reason === null) {
        for (const pair of comparisons) {
            if (maximum === null || pair.value > maximum) maximum = pair.value;
        }
    }
    return {
        kind: reason === null ? 'observed' : 'unavailable',
        reason,
        maximumSimilarity: maximum,
        rawDistance: maximum === null ? null : 1 - maximum,
        boundedNovelty: maximum === null ? null : 1 - (1 + maximum) / 2,
        comparatorCount: comparisons.length,
        comparisons,
        unit: 'caller-supplied feature vector',
    };
}
export const comparator_novelty = comparatorNovelty;

/** Mean cosine of every adjacent pair of supplied vectors. */
export function adjacentCohesion(vectors) {
    if (!Array.isArray(vectors)) {
        throw new TypeError('Expected an array of vectors');
    }
    for (const vector of vectors) cosineSimilarity(vector, vector);
    const comparisons = [];
    for (let i = 0; i + 1 < vectors.length; i += 1) {
        comparisons.push(cosineSimilarity(vectors[i], vectors[i + 1]));
    }
    const reason =
        vectors.length < 2
            ? 'At least two vectors required'
            : comparisons.some((p) => p.kind !== 'observed')
              ? 'A vector has zero norm'
              : null;
    const numerator = reason === null ? comparisons.reduce((sum, p) => sum + p.value, 0) : null;
    return {
        kind: reason === null ? 'observed' : 'unavailable',
        value: numerator === null ? null : numerator / comparisons.length,
        reason,
        numerator,
        denominator: comparisons.length,
        vectorCount: vectors.length,
        comparisons,
        unit: 'adjacent vector pair',
    };
}
export const adjacent_cohesion = adjacentCohesion;

/** Mean absolute difference of equally ordered, already standardized features. */
export function burrowsDelta(left, right) {
    if (
        !Array.isArray(left) ||
        !Array.isArray(right) ||
        [...left, ...right].some((x) => typeof x !== 'number')
    ) {
        throw new TypeError('Expected two arrays of finite numbers');
    }
    if (left.length !== right.length) throw new RangeError('Vector dimensions must match');
    if ([...left, ...right].some((x) => !Number.isFinite(x))) {
        throw new RangeError('Vector elements must be finite binary64 numbers');
    }
    const n = left.length;
    if (!n) {
        return {
            kind: 'unavailable',
            value: null,
            reason: 'No common features',
            dimension: 0,
            scale: null,
            scaledMean: null,
            scaledByHalf: false,
            unit: 'standardized feature',
        };
    }
    let diffs = left.map((x, i) => Math.abs(x - right[i]));
    const half = diffs.some((x) => !Number.isFinite(x));
    if (half) diffs = left.map((x, i) => Math.abs(x / 2 - right[i] / 2));
    let scale = 0;
    for (const d of diffs) scale = Math.max(scale, d);
    let mean = 0;
    if (scale) for (const d of diffs) mean += d / scale / n;
    let value = scale * mean;
    if (half) value *= 2;
    if (!Number.isFinite(value)) value = null;
    return {
        kind: value === null ? 'unavailable' : 'observed',
        value,
        reason: value === null ? 'Delta exceeds the finite numeric range' : null,
        dimension: n,
        scale,
        scaledMean: mean,
        scaledByHalf: half,
        unit: 'standardized feature',
    };
}
export const burrows_delta = burrowsDelta;
