/** Fraction of caller-supplied tested constraints that passed. */
export function constraintSatisfaction(passed, tested) {
    if (
        !Number.isSafeInteger(passed) ||
        !Number.isSafeInteger(tested) ||
        passed < 0 ||
        tested < 0 ||
        passed > tested
    ) {
        throw new RangeError('Counts must be safe nonnegative integers with passed <= tested');
    }
    return {
        kind: tested ? 'observed' : 'unavailable',
        value: tested ? passed / tested : null,
        reason: tested ? null : 'No constraints tested',
        numerator: passed,
        denominator: tested,
        violations: tested - passed,
        unit: 'constraint',
    };
}
export const constraint_satisfaction = constraintSatisfaction;

/** Information in bits from caller-supplied equiprobable arrangement counts. */
export function constraintInformation(valid, total) {
    if (![valid, total].every((n) => Number.isSafeInteger(n) && n >= 0) || valid > total) {
        throw new RangeError('Counts must be safe nonnegative integers with valid <= total');
    }
    let value = null;
    if (valid) {
        const x = (total - valid) / valid;
        let result = 0;
        if (x <= 0.001) {
            let term = x;
            for (let k = 1; k <= 12; k++) {
                result += k % 2 ? term / k : -term / k;
                term *= x;
            }
        } else {
            result = Math.log(1 + x);
        }
        value = result / Math.LN2;
    }
    return {
        kind: value === null ? 'unavailable' : 'observed',
        value,
        reason: valid ? null : total ? 'No valid arrangements' : 'No arrangements supplied',
        feasibility: !total ? 'unavailable' : !valid ? 'infeasible' : 'feasible',
        validCount: valid,
        totalCount: total,
        unit: 'bits',
    };
}
export const constraint_information = constraintInformation;
