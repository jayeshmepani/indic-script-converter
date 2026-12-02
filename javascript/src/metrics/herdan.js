/** Herdan C over supplied tokens; no tokenization or normalization is performed. */
export function herdanC(tokens) {
    if (!Array.isArray(tokens) || Array.from(tokens).some((x) => typeof x !== 'string')) {
        throw new TypeError('Expected an array of strings');
    }
    const tokenCount = tokens.length;
    const typeCount = new Set(tokens).size;
    const valid = tokenCount > 1;
    return {
        kind: valid ? 'observed' : 'unavailable',
        value: valid ? Math.log(typeCount) / Math.log(tokenCount) : null,
        reason: valid ? null : 'At least two tokens required',
        tokenCount,
        typeCount,
        unit: 'caller-supplied tokens',
    };
}
export const herdan_c = herdanC;
