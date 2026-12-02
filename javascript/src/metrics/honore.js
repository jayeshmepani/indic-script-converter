/** Honoré R on caller-supplied tokens, without implicit normalization. */
export function honoreR(tokens) {
    if (!Array.isArray(tokens) || Array.from(tokens).some((x) => typeof x !== 'string')) {
        throw new TypeError('Expected an array of strings');
    }
    const counts = new Map();
    for (const token of tokens) counts.set(token, (counts.get(token) ?? 0) + 1);
    const tokenCount = tokens.length;
    const typeCount = counts.size;
    const hapaxCount = [...counts.values()].filter((count) => count === 1).length;
    const valid = typeCount > 0 && hapaxCount < typeCount;
    return {
        kind: valid ? 'observed' : 'unavailable',
        value: valid ? (100 * Math.log(tokenCount)) / (1 - hapaxCount / typeCount) : null,
        reason: valid ? null : 'At least one repeated type required',
        tokenCount,
        typeCount,
        hapaxCount,
        unit: 'caller-supplied tokens',
    };
}
export const honore_r = honoreR;
