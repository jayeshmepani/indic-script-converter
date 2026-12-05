/** Maas a² on supplied tokens; no tokenization or normalization is performed. */
export function maasASquared(tokens) {
    if (!Array.isArray(tokens) || Array.from(tokens).some((x) => typeof x !== 'string')) {
        throw new TypeError('Expected an array of strings');
    }
    const tokenCount = tokens.length;
    const typeCount = new Set(tokens).size;
    const valid = tokenCount > 1;
    const logN = valid ? Math.log(tokenCount) : null;
    return {
        kind: valid ? 'observed' : 'unavailable',
        value: valid ? (logN - Math.log(typeCount)) / (logN * logN) : null,
        reason: valid ? null : 'At least two tokens required',
        tokenCount,
        typeCount,
        unit: 'caller-supplied tokens',
    };
}
export const maas_a_squared = maasASquared;
