/** Decide over caller-supplied minimum costs for licensed candidate readings. */
export function candidateDecision(costs) {
    if (!Array.isArray(costs)) throw new TypeError('Expected an array of candidate costs');
    if (Array.from(costs).some((x) => typeof x !== 'number' || !Number.isFinite(x) || x < 0)) {
        throw new RangeError('Costs must be finite nonnegative numbers');
    }
    const n = costs.length,
        matches = costs.filter((x) => x === 0).length;
    let kind, value, reason;
    if (!n) {
        kind = 'unavailable';
        value = null;
        reason = 'No candidate pronunciations';
    } else if (matches === n) {
        kind = 'observed';
        value = 'pass';
        reason = null;
    } else if (!matches) {
        kind = 'observed';
        value = 'fail';
        reason = null;
    } else {
        kind = 'uncertain';
        value = null;
        reason = 'Candidate pronunciations disagree';
    }
    return { kind, value, reason, candidateCount: n, matchingCount: matches };
}
export const candidate_decision = candidateDecision;
