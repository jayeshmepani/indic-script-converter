/** Distinct-n and repeat rate over supplied string units. */
export function ngramStatistics(units, n) {
    if (!Array.isArray(units) || Array.from(units).some((unit) => typeof unit !== 'string')) {
        throw new TypeError('Expected an array of strings');
    }
    if (!Number.isSafeInteger(n) || n <= 0) {
        throw new RangeError('n must be a positive safe integer');
    }
    const total = Math.max(0, units.length - n + 1);
    const seen = new Set();
    for (let i = 0; i < total; i += 1) {
        seen.add(JSON.stringify(units.slice(i, i + n)));
    }
    const unique = seen.size;
    return {
        n,
        unit: 'caller-supplied string',
        total,
        unique,
        kind: total ? 'observed' : 'unavailable',
        reason: total ? null : 'No n-grams available',
        distinctN: total ? unique / total : null,
        repeatRate: total ? 1 - unique / total : null,
    };
}
export const ngram_statistics = ngramStatistics;
