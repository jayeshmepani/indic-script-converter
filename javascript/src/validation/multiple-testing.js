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
