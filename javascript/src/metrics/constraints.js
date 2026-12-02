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
