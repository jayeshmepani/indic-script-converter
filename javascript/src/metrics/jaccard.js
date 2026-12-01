/** Jaccard similarity of explicitly supplied units, without normalization. */
export function jaccardSimilarity(left, right) {
    if (
        !Array.isArray(left) ||
        !Array.isArray(right) ||
        [...left, ...right].some((unit) => typeof unit !== 'string')
    ) {
        throw new TypeError('Expected two arrays of strings');
    }
    const a = new Set(left);
    const b = new Set(right);
    const numerator = [...a].filter((unit) => b.has(unit)).length;
    const denominator = new Set([...a, ...b]).size;
    return {
        kind: denominator ? 'observed' : 'unavailable',
        value: denominator ? numerator / denominator : null,
        reason: denominator ? null : 'The union is empty',
        numerator,
        denominator,
    };
}
export const jaccard_similarity = jaccardSimilarity;
