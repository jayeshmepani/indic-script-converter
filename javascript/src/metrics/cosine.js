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
