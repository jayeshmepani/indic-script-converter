/** Unsmoothed 2x2 likelihood-ratio statistic, without a p-value. */
export function likelihoodRatioG2(a, b, c, d) {
    const limit = 9007199254740991,
        cells = [a, b, c, d];
    if (!cells.every((x) => Number.isSafeInteger(x) && x >= 0 && x <= limit)) {
        throw new RangeError('Counts must be nonnegative integers within the supported limit');
    }
    const total = a + b + c + d;
    if (total > limit) throw new RangeError('Table total exceeds the supported limit');
    const rows = [a + b, c + d],
        cols = [a + c, b + d];
    const expected = total ? rows.map((r) => cols.map((k) => (r * k) / total)) : null;
    const result = {
        kind: total ? 'observed' : 'unavailable',
        value: null,
        reason: total ? null : 'Empty table',
        observed: [
            [a, b],
            [c, d],
        ],
        expected,
        rowTotals: rows,
        columnTotals: cols,
        totalCount: total,
        degenerate: Boolean(total && (rows.includes(0) || cols.includes(0))),
        maxTotal: limit,
    };
    if (!total) return result;
    const determinant = Number(BigInt(a) * BigInt(d) - BigInt(b) * BigInt(c));
    let sum = 0;
    for (let i = 0; i < 4; i++) {
        const row = rows[Math.floor(i / 2)],
            col = cols[i % 2],
            obs = cells[i];
        if (!row || !col) continue;
        const e = (row * col) / total;
        if (!obs) {
            sum += e;
            continue;
        }
        const z = (i === 0 || i === 3 ? determinant : -determinant) / (row * col);
        let h;
        if (z <= -1) {
            const ratio = obs / e;
            h = ratio * Math.log(ratio) - ratio + 1;
        } else if (Math.abs(z) < 0.01) {
            h = 0;
            let power = z * z;
            for (let k = 2; k <= 12; k++) {
                h += ((k % 2 === 0 ? 1 : -1) * power) / (k * (k - 1));
                power *= z;
            }
        } else {
            h = (1 + z) * Math.log1p(z) - z;
        }
        sum += e * h;
    }
    result.value = 2 * sum;
    return result;
}
export const likelihood_ratio_g2 = likelihoodRatioG2;
