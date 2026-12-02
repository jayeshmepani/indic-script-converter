/** HD-D: expected type-token ratio of a sample without replacement. */
export function hdD(tokens, sampleSize) {
    if (!Array.isArray(tokens) || Array.from(tokens).some((x) => typeof x !== 'string')) {
        throw new TypeError('Expected an array of strings');
    }
    if (!Number.isSafeInteger(sampleSize) || sampleSize <= 0) {
        throw new RangeError('Sample size must be a positive safe integer');
    }
    const counts = new Map();
    for (const token of tokens) counts.set(token, (counts.get(token) ?? 0) + 1);
    const tokenCount = tokens.length;
    const valid = tokenCount >= sampleSize;
    let expectedTypes = null;
    if (valid) {
        expectedTypes = 0;
        for (const frequency of counts.values()) {
            const draws = Math.min(sampleSize, frequency);
            const marked = Math.max(sampleSize, frequency);
            let probability = 0;
            for (let k = 0; k < draws; k += 1) {
                probability += (1 - probability) * (marked / (tokenCount - k));
            }
            expectedTypes += probability;
        }
    }
    return {
        kind: valid ? 'observed' : 'unavailable',
        value: valid ? expectedTypes / sampleSize : null,
        reason: valid ? null : 'Insufficient tokens for sample',
        tokenCount,
        typeCount: counts.size,
        sampleSize,
        expectedTypes,
        unit: 'caller-supplied tokens',
    };
}
export const hd_d = hdD;
