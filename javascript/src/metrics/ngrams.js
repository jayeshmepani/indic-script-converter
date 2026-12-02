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

/** Novelty of generated n-grams compared with an explicit reference. */
export function ngramNovelty(generated, reference, n) {
    if (
        !Array.isArray(generated) ||
        !Array.isArray(reference) ||
        [...generated, ...reference].some((unit) => typeof unit !== 'string')
    ) {
        throw new TypeError('Expected two arrays of strings');
    }
    if (!Number.isSafeInteger(n) || n <= 0) {
        throw new RangeError('n must be a positive safe integer');
    }
    const total = Math.max(0, generated.length - n + 1);
    const referenceTotal = Math.max(0, reference.length - n + 1);
    const reason = !total
        ? 'No generated n-grams available'
        : !referenceTotal
          ? 'No reference n-grams available'
          : null;
    let novelCount = null;
    if (reason === null) {
        const seen = new Set();
        for (let i = 0; i < referenceTotal; i += 1) {
            seen.add(JSON.stringify(reference.slice(i, i + n)));
        }
        novelCount = 0;
        for (let i = 0; i < total; i += 1) {
            if (!seen.has(JSON.stringify(generated.slice(i, i + n)))) novelCount += 1;
        }
    }
    return {
        n,
        unit: 'caller-supplied string',
        kind: reason === null ? 'observed' : 'unavailable',
        reason,
        numerator: novelCount,
        denominator: total,
        referenceNgramCount: referenceTotal,
        value: novelCount === null ? null : novelCount / total,
    };
}
export const ngram_novelty = ngramNovelty;
