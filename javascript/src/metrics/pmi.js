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
