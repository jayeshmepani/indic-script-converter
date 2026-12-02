/** NDCG@k using exponential gains and a completely supplied reference pool. */
export function ndcgAtK(judgments, k) {
    if (
        !Array.isArray(judgments) ||
        Array.from(judgments).some((x) => x !== null && (!Number.isInteger(x) || x < 0 || x > 52))
    ) {
        throw new TypeError('Expected integer grades from 0 to 52 or null');
    }
    if (!Number.isSafeInteger(k) || k <= 0) {
        throw new RangeError('k must be a positive safe integer');
    }
    let reason =
        judgments.length < k
            ? 'Fewer than k ranked items'
            : judgments.includes(null)
              ? 'Missing relevance judgments in reference pool'
              : null;
    let dcg = null;
    let idealDcg = null;
    if (reason === null) {
        const score = (values) =>
            values
                .slice(0, k)
                .reduce((sum, grade, rank) => sum + (2 ** grade - 1) / Math.log2(rank + 2), 0);
        dcg = score(judgments);
        idealDcg = score([...judgments].sort((a, b) => b - a));
        if (idealDcg === 0) reason = 'Ideal discounted gain is zero';
    }
    return {
        kind: reason === null ? 'observed' : 'unavailable',
        value: reason === null ? dcg / idealDcg : null,
        reason,
        dcg,
        idealDcg,
        k,
        poolSize: judgments.length,
        judgedCount: judgments.filter((x) => x !== null).length,
        gain: '2^grade-1',
        discount: 'log2(rank+1)',
        unit: 'ranked item',
    };
}
export const ndcg_at_k = ndcgAtK;
