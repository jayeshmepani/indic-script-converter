/** Unsmoothed PMI in bits for a caller-declared common event sample. */
export function pointwiseMutualInformation(joint, xCount, yCount, total) {
    if (![joint, xCount, yCount, total].every((n) => Number.isSafeInteger(n) && n >= 0)) {
        throw new RangeError('Counts must be safe nonnegative integers');
    }
    if (
        xCount > total ||
        yCount > total ||
        joint > Math.min(xCount, yCount) ||
        joint < xCount - (total - yCount)
    ) {
        throw new RangeError('Counts do not describe a valid joint event table');
    }
    return {
        kind: joint ? 'observed' : 'unavailable',
        value: joint ? Math.log2(joint / xCount) - Math.log2(yCount / total) : null,
        reason: joint ? null : 'PMI is not finite without positive joint count',
        jointCount: joint,
        xCount,
        yCount,
        totalCount: total,
        unit: 'bits',
        smoothing: 'none',
    };
}
export const pointwise_mutual_information = pointwiseMutualInformation;

export function conditionalEntropy(counts) {
    if (!Array.isArray(counts) || Array.from(counts).some((row) => !Array.isArray(row))) {
        throw new RangeError('Counts must be a rectangular list of rows');
    }
    const width = counts.length ? counts[0].length : 0;
    if (counts.some((row) => row.length !== width)) {
        throw new RangeError('Counts must be rectangular');
    }
    let total = 0;
    const rowTotals = counts.map((row) => {
        let sum = 0;
        for (const n of row) {
            if (!Number.isSafeInteger(n) || n < 0 || n > Number.MAX_SAFE_INTEGER - total) {
                throw new RangeError('Counts must be nonnegative safe integers with a safe total');
            }
            total += n;
            sum += n;
        }
        return sum;
    });
    let value = null;
    if (total) {
        value = 0;
        counts.forEach((row, i) => {
            for (const n of row) if (n) value -= (n / total) * Math.log2(n / rowTotals[i]);
        });
    }
    return {
        kind: total ? 'observed' : 'unavailable',
        value,
        reason: total ? null : 'Joint sample is empty',
        totalCount: total,
        rowTotals,
        unit: 'bits',
        smoothing: 'none',
    };
}
export const conditional_entropy = conditionalEntropy;

export function surprisalPerplexity(probabilities) {
    if (
        !Array.isArray(probabilities) ||
        Array.from(probabilities).some(
            (p) => typeof p !== 'number' || !Number.isFinite(p) || p < 0 || p > 1,
        )
    ) {
        throw new RangeError('Probabilities must be finite numbers in [0, 1]');
    }
    const values = probabilities.map((p) => (p > 0 ? -Math.log2(p) : null)),
        zeroCount = probabilities.filter((p) => p === 0).length;
    let value = null,
        reason = probabilities.length ? null : 'No conditional probabilities supplied';
    if (zeroCount) {
        reason = 'Zero probability implies infinite perplexity';
    } else if (probabilities.length) {
        value = Math.exp(
            probabilities.reduce((sum, p) => sum - Math.log(p) / probabilities.length, 0),
        );
        if (!Number.isFinite(value)) {
            value = null;
            reason = 'Perplexity exceeds the finite numeric range';
        }
    }
    return {
        kind: value === null ? 'unavailable' : 'observed',
        value,
        reason,
        surprisalBits: values,
        count: probabilities.length,
        zeroProbabilityCount: zeroCount,
        probabilities,
    };
}
export const surprisal_perplexity = surprisalPerplexity;

/** First-order transition entropy from a square state-by-state count matrix. */
export function transitionEntropy(counts) {
    const report = conditionalEntropy(counts);
    if (counts.some((row) => row.length !== counts.length)) {
        throw new RangeError('Transition-count matrix must be square');
    }
    const total = report.totalCount,
        rows = report.rowTotals;
    return {
        kind: report.kind,
        value: report.value,
        reason: total ? null : 'No transitions supplied',
        totalCount: total,
        rowTotals: rows,
        counts,
        startProportions: rows.map((n) => (total ? n / total : null)),
        transitionProbabilities: counts.map((row, i) =>
            row.map((n) => (rows[i] ? n / rows[i] : null)),
        ),
        unit: 'bits per transition',
        smoothing: 'none',
    };
}
export const transition_entropy = transitionEntropy;
