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

/** Weighted ordinal kappa with linear or quadratic disagreement. */
export function weightedCohenKappa(raterA, raterB, order, weighting) {
    if (
        !Array.isArray(order) ||
        order.length < 2 ||
        Array.from(order).some((label) => typeof label !== 'string') ||
        new Set(order).size !== order.length
    ) {
        throw new RangeError('Expected at least two distinct ordered string labels');
    }
    if (weighting !== 'linear' && weighting !== 'quadratic') {
        throw new RangeError('Weighting must be linear or quadratic');
    }
    const nominal = cohenKappa(raterA, raterB);
    const ranks = new Map(order.map((label, i) => [label, i]));
    if (nominal.labels.some((label) => !ranks.has(label))) {
        throw new RangeError('Complete rating pairs must use declared labels');
    }
    const n = nominal.evaluatedItems;
    let observed = null;
    let expected = null;
    let value = null;
    if (n) {
        const positions = nominal.labels.map((label) => ranks.get(label));
        const penalty = (row, column) => {
            const distance = Math.abs(positions[row] - positions[column]) / (order.length - 1);
            return weighting === 'quadratic' ? distance * distance : distance;
        };
        observed = 0;
        for (const cell of nominal.confusion) {
            observed += (cell.count / n) * penalty(cell.row, cell.column);
        }
        expected = 0;
        for (const [row, countA] of nominal.raterACounts.entries()) {
            for (const [column, countB] of nominal.raterBCounts.entries()) {
                expected += (countA / n) * (countB / n) * penalty(row, column);
            }
        }
        if (expected > 0) value = 1 - observed / expected;
    }
    let reason = null;
    if (!n) reason = 'No complete rating pairs';
    else if (value === null) reason = 'Expected weighted disagreement is zero';
    return {
        kind: value === null ? 'unavailable' : 'observed',
        value,
        reason,
        weighting,
        categoryOrder: [...order],
        observedDisagreement: observed,
        expectedDisagreement: expected,
        nominal,
    };
}

export const weighted_cohen_kappa = weightedCohenKappa;

/** Fleiss' kappa from equally rated item-by-category count rows. */
export function fleissKappa(counts) {
    if (!Array.isArray(counts)) throw new TypeError('Expected an array of count rows');
    const width = counts.length && Array.isArray(counts[0]) ? counts[0].length : 0;
    let ratings = null;
    for (const row of counts) {
        if (!Array.isArray(row) || !width || row.length !== width) {
            throw new RangeError('Count rows must have the same positive width');
        }
        if (Array.from(row).some((x) => !Number.isSafeInteger(x) || x < 0)) {
            throw new RangeError('Counts must be nonnegative safe integers');
        }
        const total = row.reduce((a, b) => a + b, 0);
        if (!Number.isSafeInteger(total) || total < 2 || (ratings !== null && total !== ratings)) {
            throw new RangeError('Each item must have the same safe rating count of at least two');
        }
        ratings = total;
    }
    const itemAgreements = [];
    const categoryProportions = Array(width).fill(0);
    let observedAgreement = null,
        expectedAgreement = null,
        numerator = null,
        denominator = null,
        value = null;
    if (counts.length) {
        for (const row of counts) {
            let agreement = 0;
            row.forEach((count, j) => {
                const proportion = count / ratings;
                categoryProportions[j] += proportion / counts.length;
                agreement += proportion * ((count - 1) / (ratings - 1));
            });
            itemAgreements.push(agreement);
        }
        observedAgreement = itemAgreements.reduce((a, b) => a + b, 0) / counts.length;
        if (
            counts[0].some(
                (count, j) => count === ratings && counts.every((row) => row[j] === ratings),
            )
        ) {
            counts[0].forEach((count, j) => {
                categoryProportions[j] = count === ratings ? 1 : 0;
            });
        }
        expectedAgreement = categoryProportions.reduce((sum, p) => sum + p * p, 0);
        numerator = observedAgreement - expectedAgreement;
        denominator = 1 - expectedAgreement;
        if (denominator > 0) value = numerator / denominator;
    }
    let reason = null;
    if (!counts.length) reason = 'No rated items';
    else if (value === null) reason = 'Expected agreement is one';
    return {
        kind: value === null ? 'unavailable' : 'observed',
        value,
        reason,
        unit: 'item',
        itemCount: counts.length,
        categoryCount: width,
        ratingsPerItem: ratings,
        itemAgreements,
        categoryProportions,
        observedAgreement,
        expectedAgreement,
        numerator,
        denominator,
    };
}
export const fleiss_kappa = fleissKappa;

/** Pearson correlation of average ranks for complete paired observations. */
export function spearmanRho(x, y) {
    if (!Array.isArray(x) || !Array.isArray(y)) {
        throw new TypeError('Expected two arrays of numbers or null');
    }
    if (x.length !== y.length) throw new RangeError('Observation lists must have equal length');
    if ([...x, ...y].some((v) => v !== null && (typeof v !== 'number' || !Number.isFinite(v)))) {
        throw new RangeError('Observations must be finite numbers or null');
    }
    const pairs = [];
    for (let i = 0; i < x.length; i++) {
        if (x[i] !== null && y[i] !== null) pairs.push([x[i], y[i]]);
    }
    function ranks(values) {
        const order = values.map((_, i) => i).sort((a, b) => values[a] - values[b]);
        const result = Array(order.length).fill(0);
        let start = 0;
        while (start < order.length) {
            let end = start + 1;
            while (end < order.length && values[order[end]] === values[order[start]]) end++;
            const rank = (start + 1 + end) / 2;
            for (let position = start; position < end; position++) result[order[position]] = rank;
            start = end;
        }
        return result;
    }
    const ranksX = ranks(pairs.map((pair) => pair[0]));
    const ranksY = ranks(pairs.map((pair) => pair[1]));
    const n = pairs.length,
        mean = (n + 1) / 2;
    let cross = 0,
        varianceX = 0,
        varianceY = 0;
    for (let i = 0; i < n; i++) {
        const dx = ranksX[i] - mean,
            dy = ranksY[i] - mean;
        cross += dx * dy;
        varianceX += dx * dx;
        varianceY += dy * dy;
    }
    const denominator = Math.sqrt(varianceX) * Math.sqrt(varianceY);
    const value = n >= 2 && denominator ? Math.max(-1, Math.min(1, cross / denominator)) : null;
    let reason = null;
    if (n < 2) reason = 'Fewer than two complete pairs';
    else if (!denominator) reason = 'At least one rank sequence is constant';
    return {
        kind: value === null ? 'unavailable' : 'observed',
        value,
        reason,
        unit: 'item',
        totalItems: x.length,
        evaluatedItems: n,
        excludedItems: x.length - n,
        coverage: x.length ? n / x.length : null,
        ranksX,
        ranksY,
        numerator: cross,
        denominator,
        rankSquaredDeviationX: varianceX,
        rankSquaredDeviationY: varianceY,
    };
}
export const spearman_rho = spearmanRho;

/** Kendall tau-b over complete pairs. Uses quadratic-time pair enumeration. */
export function kendallTauB(x, y) {
    const ranked = spearmanRho(x, y);
    const n = ranked.evaluatedItems;
    if ((n * (n - 1)) / 2 > Number.MAX_SAFE_INTEGER) {
        throw new RangeError('Pair count exceeds the safe integer range');
    }
    let concordant = 0,
        discordant = 0,
        tiesXOnly = 0,
        tiesYOnly = 0,
        tiesBoth = 0;
    for (let i = 0; i < n; i++) {
        for (let j = i + 1; j < n; j++) {
            const a = Math.sign(ranked.ranksX[i] - ranked.ranksX[j]);
            const b = Math.sign(ranked.ranksY[i] - ranked.ranksY[j]);
            if (a === 0 && b === 0) tiesBoth++;
            else if (a === 0) tiesXOnly++;
            else if (b === 0) tiesYOnly++;
            else if (a === b) concordant++;
            else discordant++;
        }
    }
    const numerator = concordant - discordant;
    const denominator =
        Math.sqrt(concordant + discordant + tiesXOnly) *
        Math.sqrt(concordant + discordant + tiesYOnly);
    const value = denominator ? Math.max(-1, Math.min(1, numerator / denominator)) : null;
    return {
        kind: value === null ? 'unavailable' : 'observed',
        value,
        reason: value === null ? 'Insufficient variation in paired observations' : null,
        unit: 'item pair',
        totalItems: x.length,
        evaluatedItems: n,
        excludedItems: x.length - n,
        coverage: x.length ? n / x.length : null,
        concordant,
        discordant,
        tiesXOnly,
        tiesYOnly,
        tiesBoth,
        numerator,
        denominator,
    };
}
export const kendall_tau_b = kendallTauB;

/** Paired x-y differences with 1.96-sample-SD limits of agreement. */
export function blandAltman(x, y) {
    const validated = spearmanRho(x, y);
    const n = validated.evaluatedItems;
    const points = [];
    let reason = null;
    for (let i = 0; i < x.length; i++) {
        if (x[i] === null || y[i] === null) continue;
        const difference = x[i] - y[i];
        const total = x[i] + y[i];
        const mean = Number.isFinite(total) ? total / 2 : x[i] / 2 + y[i] / 2;
        if (!Number.isFinite(difference) || !Number.isFinite(mean)) {
            reason = 'Paired differences exceed the finite numeric range';
            break;
        }
        points.push({ mean, difference });
    }
    let bias = null,
        sd = null,
        lower = null,
        upper = null;
    if (reason === null && n < 2) {
        reason = 'Fewer than two complete pairs';
    } else if (reason === null) {
        let origin = points[0].difference;
        let offsets = points.map((point) => point.difference - origin);
        if (!offsets.every(Number.isFinite)) {
            origin = 0;
            offsets = points.map((point) => point.difference);
        }
        let scale = 0;
        for (const offset of offsets) scale = Math.max(scale, Math.abs(offset));
        if (scale) {
            let average = 0;
            for (const offset of offsets) average += offset / scale / n;
            let squared = 0;
            for (const offset of offsets) squared += (offset / scale - average) ** 2;
            bias = origin + average * scale;
            sd = Math.sqrt(squared / (n - 1)) * scale;
        } else {
            bias = origin;
            sd = 0;
        }
        lower = bias - 1.96 * sd;
        upper = bias + 1.96 * sd;
        if (![bias, sd, lower, upper].every(Number.isFinite)) {
            reason = 'Agreement limits exceed the finite numeric range';
            bias = sd = lower = upper = null;
        }
    }
    return {
        kind: reason ? 'unavailable' : 'observed',
        value: reason ? null : { bias, sampleSD: sd, lowerLimit: lower, upperLimit: upper },
        reason,
        unit: 'paired measurement',
        totalItems: x.length,
        evaluatedItems: n,
        excludedItems: x.length - n,
        coverage: x.length ? n / x.length : null,
        differenceConvention: 'x-y',
        limitMultiplier: 1.96,
        points: points.length === n ? points : null,
    };
}
export const bland_altman = blandAltman;

function exactIntegerOrder(values) {
    if (!Array.isArray(values)) {
        throw new TypeError('Expected an array of canonical integer strings or null');
    }
    if (
        values.some(
            (v) =>
                v !== null && (typeof v !== 'string' || !/^(?:0|-?[1-9][0-9]*)$(?![\s\S])/.test(v)),
        )
    ) {
        throw new RangeError('Expected canonical decimal integer strings or null');
    }
    const compare = (a, b) => {
        const an = a.startsWith('-'),
            bn = b.startsWith('-');
        if (an !== bn) return an ? -1 : 1;
        const aa = an ? a.slice(1) : a,
            bb = bn ? b.slice(1) : b;
        const order =
            aa.length === bb.length
                ? aa < bb
                    ? -1
                    : aa > bb
                      ? 1
                      : 0
                : aa.length < bb.length
                  ? -1
                  : 1;
        return an ? -order : order;
    };
    const ordered = [...new Set(values.filter((v) => v !== null))].sort(compare);
    const positions = new Map(ordered.map((value, i) => [value, i]));
    return values.map((value) => (value === null ? null : positions.get(value)));
}

/** Rank canonical decimal integer strings without binary64 input rounding. */
export function spearmanExactIntegers(x, y) {
    return spearmanRho(exactIntegerOrder(x), exactIntegerOrder(y));
}

/** Kendall tau-b for canonical decimal integer strings. */
export function kendallExactIntegers(x, y) {
    return kendallTauB(exactIntegerOrder(x), exactIntegerOrder(y));
}

function decimalIntegerStrings(values) {
    if (!Array.isArray(values)) throw new TypeError('Expected an array of decimal strings or null');
    const pattern = /^-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?$(?![\s\S])/;
    if ([...values].some((v) => v !== null && (typeof v !== 'string' || !pattern.test(v)))) {
        throw new RangeError('Expected plain decimal strings or null');
    }
    let scale = 0;
    for (const v of values) if (v !== null) scale = Math.max(scale, (v.split('.')[1] ?? '').length);
    return values.map((v) => {
        if (v === null) return null;
        const negative = v.startsWith('-');
        const [whole, fraction = ''] = (negative ? v.slice(1) : v).split('.');
        const digits =
            (whole + fraction + '0'.repeat(scale - fraction.length)).replace(/^0+/, '') || '0';
        return negative && digits !== '0' ? `-${digits}` : digits;
    });
}

/** Compute Spearman rho for plain decimal strings with exact input ordering. */
export function spearmanExactDecimals(x, y) {
    return spearmanExactIntegers(decimalIntegerStrings(x), decimalIntegerStrings(y));
}

/** Compute Kendall tau-b for plain decimal strings with exact input ordering. */
export function kendallExactDecimals(x, y) {
    return kendallExactIntegers(decimalIntegerStrings(x), decimalIntegerStrings(y));
}

/** Matched-pairs rank-biserial effect for safe integer differences. */
export function pairedRankBiserial(differences) {
    if (!Array.isArray(differences)) {
        throw new TypeError('Expected an array of integer differences');
    }
    if (Array.from(differences).some((x) => !Number.isSafeInteger(x))) {
        throw new RangeError('Differences must be safe integers');
    }
    const values = differences.filter((x) => x !== 0).sort((a, b) => Math.abs(a) - Math.abs(b));
    const n = values.length;
    if (n > 94906265) throw new RangeError('Doubled rank sum exceeds safe integer range');
    const base = {
        pairCount: differences.length,
        nonzeroCount: n,
        zeroCount: differences.length - n,
        tiePolicy: 'absolute-value midranks',
        zeroPolicy: 'exclude',
    };
    if (!n) {
        return {
            ...base,
            kind: 'unavailable',
            value: null,
            reason: 'No nonzero differences',
            positiveRankSumTimesTwo: 0,
            negativeRankSumTimesTwo: 0,
            numerator: 0,
            denominator: 0,
            tiedGroups: 0,
        };
    }
    let pos = 0,
        neg = 0,
        ties = 0;
    for (let i = 0; i < n;) {
        let j = i + 1;
        while (j < n && Math.abs(values[j]) === Math.abs(values[i])) j++;
        const rank2 = i + 1 + j;
        if (j - i > 1) ties++;
        for (let k = i; k < j; k++) {
            if (values[k] > 0) pos += rank2;
            else neg += rank2;
        }
        i = j;
    }
    const denominator = pos + neg,
        numerator = pos - neg;
    return {
        ...base,
        kind: 'observed',
        value: numerator / denominator,
        reason: null,
        positiveRankSumTimesTwo: pos,
        negativeRankSumTimesTwo: neg,
        numerator,
        denominator,
        tiedGroups: ties,
    };
}
export const paired_rank_biserial = pairedRankBiserial;

/** Cliff's delta for two independent samples of safe integer observations. */
export function cliffsDelta(first, second) {
    if (!Array.isArray(first) || !Array.isArray(second)) {
        throw new TypeError('Expected two arrays of integer observations');
    }
    if ([...first, ...second].some((x) => !Number.isSafeInteger(x))) {
        throw new RangeError('Observations must be safe integers');
    }
    const n = first.length,
        m = second.length;
    if (m && n > Math.floor(Number.MAX_SAFE_INTEGER / m)) {
        throw new RangeError('Pair count exceeds safe integer range');
    }
    const base = { firstCount: n, secondCount: m, orientation: 'first compared with second' };
    if (!n || !m) {
        return {
            ...base,
            kind: 'unavailable',
            value: null,
            reason: 'An independent sample is empty',
            wins: 0,
            losses: 0,
            ties: 0,
            numerator: 0,
            denominator: 0,
        };
    }
    const sorted = [...second].sort((a, b) => (a < b ? -1 : a > b ? 1 : 0));
    let wins = 0,
        losses = 0,
        ties = 0;
    for (const x of first) {
        const bound = (upper) => {
            let low = 0,
                high = m;
            while (low < high) {
                const mid = low + Math.floor((high - low) / 2);
                if (sorted[mid] < x || (upper && sorted[mid] === x)) low = mid + 1;
                else high = mid;
            }
            return low;
        };
        const low = bound(false),
            high = bound(true);
        wins += low;
        ties += high - low;
        losses += m - high;
    }
    const numerator = wins - losses,
        denominator = n * m;
    return {
        ...base,
        kind: 'observed',
        value: numerator / denominator,
        reason: null,
        wins,
        losses,
        ties,
        numerator,
        denominator,
    };
}
export const cliffs_delta = cliffsDelta;
