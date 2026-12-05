/** Adjust a complete caller-defined family and preserve input order. */
export function adjustPValues(values, method) {
    if (!Array.isArray(values)) throw new TypeError('Expected an array of p-values');
    if (!['bonferroni', 'benjamini-hochberg'].includes(method)) {
        throw new RangeError('Unknown adjustment method');
    }
    if (
        Array.from(values).some(
            (p) => typeof p !== 'number' || !Number.isFinite(p) || p < 0 || p > 1,
        )
    ) {
        throw new RangeError('p-values must be finite numbers in [0, 1]');
    }
    const n = values.length;
    if (!n) {
        return {
            kind: 'unavailable',
            value: null,
            reason: 'Empty hypothesis family',
            method,
            familySize: 0,
        };
    }
    let adjusted;
    if (method === 'bonferroni') {
        adjusted = values.map((p) => Math.min(1, p * n));
    } else {
        const order = Array.from({ length: n }, (_, i) => i).sort(
            (a, b) => values[a] - values[b] || a - b,
        );
        adjusted = Array(n).fill(0);
        let running = 1;
        for (let rank = n; rank > 0; rank -= 1) {
            const i = order[rank - 1];
            running = Math.min(running, (values[i] * n) / rank);
            adjusted[i] = running;
        }
    }
    return { kind: 'observed', value: adjusted, reason: null, method, familySize: n };
}
export const adjust_p_values = adjustPValues;

/** Exact two-sided sign-flip test for integer paired differences; maximum 20 pairs. */
export function exactPairedSignFlip(differences, alternative = 'two-sided') {
    if (!['two-sided', 'greater', 'less'].includes(alternative)) {
        throw new RangeError('Unknown alternative');
    }
    const label =
        alternative === 'two-sided'
            ? 'two-sided absolute sum'
            : alternative === 'greater'
              ? 'greater signed sum'
              : 'less signed sum';
    if (!Array.isArray(differences)) {
        throw new TypeError('Expected an array of integer paired differences');
    }
    if (differences.length > 20) {
        throw new RangeError('At most 20 paired differences are supported');
    }
    if (Array.from(differences).some((d) => !Number.isSafeInteger(d))) {
        throw new RangeError('Differences must be safe integers');
    }
    let magnitude = 0;
    for (const d of differences) {
        if (Math.abs(d) > Number.MAX_SAFE_INTEGER - magnitude) {
            throw new RangeError('Sum of absolute differences exceeds safe integer range');
        }
        magnitude += Math.abs(d);
    }
    const n = differences.length;
    const base = {
        pairCount: n,
        alternative: label,
        method: 'exact sign flips',
    };
    if (!n) {
        return {
            ...base,
            kind: 'unavailable',
            value: null,
            reason: 'No paired differences',
            observedSum: null,
            extremeCount: 0,
            assignmentCount: 0,
        };
    }
    const observedSum = differences.reduce((a, b) => a + b, 0),
        assignmentCount = 2 ** n;
    let extremeCount = 0;
    for (let mask = 0; mask < assignmentCount; mask++) {
        let total = 0;
        for (let i = 0; i < n; i++) total += (mask >> i) & 1 ? differences[i] : -differences[i];
        if (
            alternative === 'two-sided'
                ? Math.abs(total) >= Math.abs(observedSum)
                : alternative === 'greater'
                  ? total >= observedSum
                  : total <= observedSum
        ) {
            extremeCount++;
        }
    }
    return {
        ...base,
        kind: 'observed',
        value: extremeCount / assignmentCount,
        reason: null,
        observedSum,
        extremeCount,
        assignmentCount,
    };
}
export const exact_paired_sign_flip = exactPairedSignFlip;
