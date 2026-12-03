/** Nominal Cohen's kappa over aligned, complete rating pairs. */
export function cohenKappa(raterA, raterB) {
    if (!Array.isArray(raterA) || !Array.isArray(raterB)) {
        throw new TypeError('Expected two arrays of string labels or null');
    }
    if (raterA.length !== raterB.length) {
        throw new RangeError('Rating lists must have equal length');
    }
    const indices = new Map();
    const raterACounts = [];
    const raterBCounts = [];
    const cells = new Map();
    let evaluatedItems = 0;
    let agreementCount = 0;
    for (let i = 0; i < raterA.length; i++) {
        const a = raterA[i];
        const b = raterB[i];
        if ([a, b].some((label) => label !== null && typeof label !== 'string')) {
            throw new TypeError('Ratings must be strings or null');
        }
        if (a === null || b === null) continue;
        for (const label of [a, b]) {
            if (!indices.has(label)) {
                indices.set(label, indices.size);
                raterACounts.push(0);
                raterBCounts.push(0);
            }
        }
        const row = indices.get(a);
        const column = indices.get(b);
        raterACounts[row]++;
        raterBCounts[column]++;
        const key = `${row}:${column}`;
        if (!cells.has(key)) cells.set(key, { row, column, count: 0 });
        cells.get(key).count++;
        if (a === b) agreementCount++;
        evaluatedItems++;
    }
    let observedAgreement = null;
    let expectedAgreement = null;
    let numerator = null;
    let denominator = null;
    let value = null;
    if (evaluatedItems) {
        observedAgreement = agreementCount / evaluatedItems;
        expectedAgreement = 0;
        for (let i = 0; i < indices.size; i++) {
            expectedAgreement +=
                (raterACounts[i] / evaluatedItems) * (raterBCounts[i] / evaluatedItems);
        }
        numerator = observedAgreement - expectedAgreement;
        denominator = 1 - expectedAgreement;
        if (denominator) value = numerator / denominator;
    }
    let reason = null;
    if (!evaluatedItems) reason = 'No complete rating pairs';
    else if (value === null) reason = 'Expected agreement is one';
    return {
        kind: value === null ? 'unavailable' : 'observed',
        value,
        reason,
        unit: 'item',
        totalItems: raterA.length,
        evaluatedItems,
        excludedItems: raterA.length - evaluatedItems,
        coverage: raterA.length ? evaluatedItems / raterA.length : null,
        agreementCount,
        observedAgreement,
        expectedAgreement,
        numerator,
        denominator,
        labels: [...indices.keys()],
        raterACounts,
        raterBCounts,
        confusion: [...cells.values()],
    };
}

export const cohen_kappa = cohenKappa;
