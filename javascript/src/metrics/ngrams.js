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

/** Single-reference clipped n-gram recall over supplied units. */
export function rougeN(candidate, reference, n) {
    if (
        !Array.isArray(candidate) ||
        !Array.isArray(reference) ||
        [...candidate, ...reference].some((x) => typeof x !== 'string')
    ) {
        throw new TypeError('Expected two arrays of strings');
    }
    if (!Number.isSafeInteger(n) || n <= 0) {
        throw new RangeError('n must be a positive safe integer');
    }
    const candidateCount = Math.max(0, candidate.length - n + 1);
    const referenceCount = Math.max(0, reference.length - n + 1);
    const counts = (units, total) => {
        const map = new Map();
        for (let i = 0; i < total; i += 1) {
            const key = JSON.stringify(units.slice(i, i + n));
            map.set(key, (map.get(key) ?? 0) + 1);
        }
        return map;
    };
    const c = counts(candidate, candidateCount),
        ref = counts(reference, referenceCount);
    let overlap = 0;
    for (const [key, count] of ref) overlap += Math.min(count, c.get(key) ?? 0);
    return {
        kind: referenceCount ? 'observed' : 'unavailable',
        value: referenceCount ? overlap / referenceCount : null,
        reason: referenceCount ? null : 'No reference n-grams available',
        n,
        unit: 'caller-supplied string',
        numerator: overlap,
        denominator: referenceCount,
        candidateNgramCount: candidateCount,
    };
}
export const rouge_n = rougeN;

/** Single-reference clipped n-gram precision, recall and F1. */
export function rougeNScores(candidate, reference, n) {
    const base = rougeN(candidate, reference, n);
    const overlap = base.numerator,
        candidateCount = base.candidateNgramCount,
        referenceCount = base.denominator;
    const measure = (numerator, denominator, reason) => ({
        kind: denominator ? 'observed' : 'unavailable',
        value: denominator ? numerator / denominator : null,
        reason: denominator ? null : reason,
        numerator,
        denominator,
    });
    const precision = measure(overlap, candidateCount, 'No candidate n-grams available');
    const recall = measure(overlap, referenceCount, 'No reference n-grams available');
    const f1 = measure(2 * overlap, candidateCount + referenceCount, 'No n-grams available');
    if (!candidateCount || !referenceCount) {
        f1.kind = 'unavailable';
        f1.value = null;
        f1.reason = 'Precision or recall is unavailable';
    }
    return {
        n,
        unit: 'caller-supplied string',
        overlapCount: overlap,
        candidateNgramCount: candidateCount,
        referenceNgramCount: referenceCount,
        precision,
        recall,
        f1,
    };
}
export const rouge_n_scores = rougeNScores;

/** Best pairwise ROUGE-N recall; every reference must be evaluable. */
export function rougeNBestReference(candidate, references, n) {
    rougeN(candidate, [], n);
    if (!Array.isArray(references) || Array.from(references).some((x) => !Array.isArray(x))) {
        throw new TypeError('Expected an array of reference arrays');
    }
    const scores = references.map((ref) => rougeN(candidate, ref, n));
    const evaluated = scores.filter((score) => score.kind === 'observed').length;
    const reason = !scores.length
        ? 'No references supplied'
        : evaluated < scores.length
          ? 'Reference n-grams unavailable'
          : null;
    let value = null,
        indices = null;
    if (reason === null) {
        value = scores[0].value;
        for (const score of scores) {
            if (score.value > value) value = score.value;
        }
        indices = scores.flatMap((score, i) => (score.value === value ? [i] : []));
    }
    return {
        kind: reason === null ? 'observed' : 'unavailable',
        value,
        reason,
        n,
        unit: 'caller-supplied string',
        policy: 'maximum-pairwise-recall',
        referenceCount: scores.length,
        evaluatedReferenceCount: evaluated,
        bestReferenceIndices: indices,
        pairwise: scores,
    };
}
export const rouge_n_best_reference = rougeNBestReference;

/** Pooled-reference ROUGE-N recall over fully evaluable references. */
export function rougeNPooledRecall(candidate, references, n) {
    const base = rougeNBestReference(candidate, references, n);
    let numerator = 0,
        denominator = 0;
    for (const score of base.pairwise) {
        numerator += score.numerator;
        denominator += score.denominator;
    }
    return {
        kind: base.kind,
        value: base.kind === 'observed' ? numerator / denominator : null,
        reason: base.reason,
        n,
        unit: 'caller-supplied string',
        policy: 'pooled-reference-recall',
        numerator,
        denominator,
        referenceCount: base.referenceCount,
        evaluatedReferenceCount: base.evaluatedReferenceCount,
        pairwise: base.pairwise,
    };
}
export const rouge_n_pooled_recall = rougeNPooledRecall;

/** Mean of leave-one-reference-out best pairwise ROUGE-N recalls. */
export function rougeNJackknifeRecall(candidate, references, n) {
    const base = rougeNBestReference(candidate, references, n);
    const scores = base.pairwise;
    const reason = base.reason ?? (scores.length < 2 ? 'At least two references required' : null);
    let leaveOneOut = null,
        value = null;
    if (reason === null) {
        let first = -1,
            second = -1,
            bestIndex = -1;
        for (let i = 0; i < scores.length; i += 1) {
            const x = scores[i].value;
            if (x >= first) {
                second = first;
                first = x;
                bestIndex = i;
            } else if (x > second) {
                second = x;
            }
        }
        leaveOneOut = scores.map((_, i) => (i === bestIndex ? second : first));
        let total = 0;
        for (const x of leaveOneOut) total += x;
        value = total / scores.length;
    }
    return {
        kind: reason === null ? 'observed' : 'unavailable',
        value,
        reason,
        n,
        unit: 'caller-supplied string',
        policy: 'jackknife-mean-best-pairwise-recall',
        referenceCount: base.referenceCount,
        evaluatedReferenceCount: base.evaluatedReferenceCount,
        leaveOneOutScores: leaveOneOut,
        pairwise: scores,
    };
}
export const rouge_n_jackknife_recall = rougeNJackknifeRecall;
