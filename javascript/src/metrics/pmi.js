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
