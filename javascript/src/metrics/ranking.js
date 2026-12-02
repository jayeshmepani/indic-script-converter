/** Precision over the first k ranked, fully judged items. */
export function precisionAtK(judgments, k) {
    if (
        !Array.isArray(judgments) ||
        Array.from(judgments).some((x) => x !== null && typeof x !== 'boolean')
    ) {
        throw new TypeError('Expected an array of booleans or null judgments');
    }
    if (!Number.isSafeInteger(k) || k <= 0) {
        throw new RangeError('k must be a positive safe integer');
    }
    const top = judgments.slice(0, k);
    const retrieved = top.length;
    const judged = top.filter((x) => x !== null).length;
    const reason =
        retrieved < k
            ? 'Fewer than k ranked items'
            : judged < k
              ? 'Missing relevance judgments in top k'
              : null;
    const numerator = reason === null ? top.filter((x) => x === true).length : null;
    return {
        kind: reason === null ? 'observed' : 'unavailable',
        value: numerator === null ? null : numerator / k,
        reason,
        numerator,
        denominator: k,
        retrievedCount: retrieved,
        judgedCount: judged,
        unit: 'ranked item',
    };
}
export const precision_at_k = precisionAtK;
