import { candidateDecision } from '../validation/decision.js';

/** Minimum weighted phone edit cost and deterministic traceback.
 * Missing substitutions are forbidden; matching phones cost zero.
 * Zero cost does not by itself certify a linguistic license.
 */
export function weightedPhoneEditDistance(
    source,
    target,
    insertionCost,
    deletionCost,
    substitutions,
    threshold,
) {
    if (!Array.isArray(source) || !Array.isArray(target)) {
        throw new TypeError('Phone sequences must be lists');
    }
    if ([...source, ...target].some((v) => typeof v !== 'string' || !v)) {
        throw new RangeError('Phones must be nonempty strings');
    }
    const validCost = (v) => typeof v === 'number' && Number.isFinite(v) && v >= 0;
    if (![insertionCost, deletionCost, threshold].every(validCost)) {
        throw new RangeError('Costs and threshold must be finite and nonnegative');
    }
    if (!Array.isArray(substitutions)) throw new TypeError('Substitutions must be a list');
    const weights = new Map();
    for (const row of substitutions) {
        if (
            !Array.isArray(row) ||
            row.length !== 3 ||
            typeof row[0] !== 'string' ||
            !row[0] ||
            typeof row[1] !== 'string' ||
            !row[1] ||
            !validCost(row[2])
        ) {
            throw new RangeError('Invalid substitution triple');
        }
        const key = JSON.stringify([row[0], row[1]]);
        if (weights.has(key) || row[0] === row[1]) {
            throw new RangeError('Duplicate or identical substitution pair');
        }
        weights.set(key, row[2]);
    }
    const n = source.length,
        m = target.length;
    const dp = Array.from({ length: n + 1 }, () => Array(m + 1).fill(Infinity));
    const back = Array.from({ length: n + 1 }, () => Array(m + 1).fill(null));
    dp[0][0] = 0;
    for (let i = 0; i <= n; i++) {
        for (let j = 0; j <= m; j++) {
            if (!i && !j) continue;
            const choices = [];
            if (i && j) {
                const a = source[i - 1],
                    b = target[j - 1];
                const cost = a === b ? 0 : weights.get(JSON.stringify([a, b]));
                if (cost !== undefined) {
                    choices.push([
                        dp[i - 1][j - 1] + cost,
                        a === b ? 'match' : 'substitute',
                        i - 1,
                        j - 1,
                        cost,
                    ]);
                }
            }
            if (i) choices.push([dp[i - 1][j] + deletionCost, 'delete', i - 1, j, deletionCost]);
            if (j) choices.push([dp[i][j - 1] + insertionCost, 'insert', i, j - 1, insertionCost]);
            let selected = choices[0];
            for (const choice of choices.slice(1)) if (choice[0] < selected[0]) selected = choice;
            dp[i][j] = selected[0];
            back[i][j] = selected.slice(1);
        }
    }
    const total = dp[n][m];
    const result = {
        kind: Number.isFinite(total) ? 'observed' : 'unavailable',
        cost: null,
        normalizedCost: null,
        threshold,
        withinThreshold: null,
        zeroCost: null,
        trace: null,
        normalizationLength: Math.max(n, m),
        reason: null,
    };
    if (!Number.isFinite(total)) {
        result.reason = 'Edit cost exceeds the finite numeric range';
        return result;
    }
    const trace = [];
    let i = n,
        j = m;
    while (i || j) {
        const [operation, pi, pj, cost] = back[i][j];
        trace.push({
            operation,
            sourceIndex: operation === 'insert' ? null : pi,
            targetIndex: operation === 'delete' ? null : pj,
            cost,
        });
        i = pi;
        j = pj;
    }
    trace.reverse();
    Object.assign(result, {
        cost: total,
        normalizedCost: n || m ? total / Math.max(n, m) : null,
        withinThreshold: total <= threshold,
        zeroCost: total === 0,
        trace,
    });
    return result;
}
export const weighted_phone_edit_distance = weightedPhoneEditDistance;

/** Caller asserts template licensing, candidate completeness and cost validity. */
export function comparePhoneCandidates(
    candidates,
    templates,
    insertionCost,
    deletionCost,
    substitutions,
    threshold,
) {
    if (!Array.isArray(candidates) || !Array.isArray(templates)) {
        throw new TypeError('Candidates and templates must be lists');
    }
    weightedPhoneEditDistance([], [], insertionCost, deletionCost, substitutions, threshold);
    for (const seq of [...candidates, ...templates]) {
        if (!Array.isArray(seq) || seq.some((p) => typeof p !== 'string' || !p)) {
            throw new RangeError('Phone sequences must be lists of nonempty strings');
        }
    }
    if (!candidates.length || !templates.length) {
        return {
            kind: 'unavailable',
            reason: 'Candidates and licensed templates are required',
            candidates: [],
            decision: null,
        };
    }
    const results = [];
    for (const candidate of candidates) {
        let best = null;
        for (let index = 0; index < templates.length; index++) {
            const result = weightedPhoneEditDistance(
                candidate,
                templates[index],
                insertionCost,
                deletionCost,
                substitutions,
                threshold,
            );
            if (result.kind === 'observed' && (best === null || result.cost < best.result.cost)) {
                best = { templateIndex: index, result };
            }
        }
        if (best === null) {
            return {
                kind: 'unavailable',
                reason: 'No finite edit cost for a candidate',
                candidates: results,
                decision: null,
            };
        }
        results.push(best);
    }
    return {
        kind: 'observed',
        reason: null,
        candidates: results,
        decision: candidateDecision(results.map((r) => r.result.cost)),
    };
}
