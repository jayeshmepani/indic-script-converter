import { inspectUnicodeScalars } from '../text-inspection.js';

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

export function conditionalEntropy(counts) {
    if (!Array.isArray(counts) || Array.from(counts).some((row) => !Array.isArray(row))) {
        throw new RangeError('Counts must be a rectangular list of rows');
    }
    const width = counts.length ? counts[0].length : 0;
    if (counts.some((row) => row.length !== width)) {
        throw new RangeError('Counts must be rectangular');
    }
    let total = 0;
    const rowTotals = counts.map((row) => {
        let sum = 0;
        for (const n of row) {
            if (!Number.isSafeInteger(n) || n < 0 || n > Number.MAX_SAFE_INTEGER - total) {
                throw new RangeError('Counts must be nonnegative safe integers with a safe total');
            }
            total += n;
            sum += n;
        }
        return sum;
    });
    let value = null;
    if (total) {
        value = 0;
        counts.forEach((row, i) => {
            for (const n of row) if (n) value -= (n / total) * Math.log2(n / rowTotals[i]);
        });
    }
    return {
        kind: total ? 'observed' : 'unavailable',
        value,
        reason: total ? null : 'Joint sample is empty',
        totalCount: total,
        rowTotals,
        unit: 'bits',
        smoothing: 'none',
    };
}
export const conditional_entropy = conditionalEntropy;

export function mutualInformation(counts) {
    const report = conditionalEntropy(counts),
        total = report.totalCount,
        columns = Array(counts.length ? counts[0].length : 0).fill(0);
    for (const row of counts) row.forEach((n, i) => (columns[i] += n));
    const entropy = total
        ? columns.reduce((sum, n) => (n ? sum - (n / total) * Math.log2(n / total) : sum), 0)
        : null;
    return {
        kind: report.kind,
        value: total ? entropy - report.value : null,
        reason: report.reason,
        totalCount: total,
        rowTotals: report.rowTotals,
        columnTotals: columns,
        entropyY: entropy,
        conditionalEntropyYGivenX: report.value,
        unit: 'bits',
        smoothing: 'none',
    };
}
export const mutual_information = mutualInformation;

export function jensenShannonDivergence(pCounts, qCounts) {
    const report = conditionalEntropy([pCounts, qCounts]);
    const [pTotal, qTotal] = report.rowTotals;
    let hp = null,
        hq = null,
        hm = null,
        value = null;
    if (pTotal && qTotal) {
        const p = pCounts.map((n) => n / pTotal),
            q = qCounts.map((n) => n / qTotal);
        const entropy = (values) =>
            values.reduce((sum, x) => (x ? sum - x * Math.log2(x) : sum), 0);
        hp = entropy(p);
        hq = entropy(q);
        hm = entropy(p.map((x, i) => (x + q[i]) / 2));
        value = hm - (hp + hq) / 2;
    }
    return {
        kind: value === null ? 'unavailable' : 'observed',
        reason: value === null ? 'Both samples require positive evidence' : null,
        value,
        pCounts,
        qCounts,
        pTotal,
        qTotal,
        entropyP: hp,
        entropyQ: hq,
        entropyMixture: hm,
        unit: 'bits',
        smoothing: 'none',
    };
}
export const jensen_shannon_divergence = jensenShannonDivergence;

export function surprisalPerplexity(probabilities) {
    if (
        !Array.isArray(probabilities) ||
        Array.from(probabilities).some(
            (p) => typeof p !== 'number' || !Number.isFinite(p) || p < 0 || p > 1,
        )
    ) {
        throw new RangeError('Probabilities must be finite numbers in [0, 1]');
    }
    const values = probabilities.map((p) => (p > 0 ? -Math.log2(p) : null)),
        zeroCount = probabilities.filter((p) => p === 0).length;
    let value = null,
        reason = probabilities.length ? null : 'No conditional probabilities supplied';
    if (zeroCount) {
        reason = 'Zero probability implies infinite perplexity';
    } else if (probabilities.length) {
        value = Math.exp(
            probabilities.reduce((sum, p) => sum - Math.log(p) / probabilities.length, 0),
        );
        if (!Number.isFinite(value)) {
            value = null;
            reason = 'Perplexity exceeds the finite numeric range';
        }
    }
    return {
        kind: value === null ? 'unavailable' : 'observed',
        value,
        reason,
        surprisalBits: values,
        count: probabilities.length,
        zeroProbabilityCount: zeroCount,
        probabilities,
    };
}
export const surprisal_perplexity = surprisalPerplexity;

/** First-order transition entropy from a square state-by-state count matrix. */
export function transitionEntropy(counts) {
    const report = conditionalEntropy(counts);
    if (counts.some((row) => row.length !== counts.length)) {
        throw new RangeError('Transition-count matrix must be square');
    }
    const total = report.totalCount,
        rows = report.rowTotals;
    return {
        kind: report.kind,
        value: report.value,
        reason: total ? null : 'No transitions supplied',
        totalCount: total,
        rowTotals: rows,
        counts,
        startProportions: rows.map((n) => (total ? n / total : null)),
        transitionProbabilities: counts.map((row, i) =>
            row.map((n) => (rows[i] ? n / rows[i] : null)),
        ),
        unit: 'bits per transition',
        smoothing: 'none',
    };
}
export const transition_entropy = transitionEntropy;

/** Count directed adjacent transitions in a caller-supplied state sequence. */
export function transitionEntropyFromStates(units) {
    if (!Array.isArray(units) || Array.from(units).some((u) => typeof u !== 'string')) {
        throw new TypeError('Expected an array of strings');
    }
    if (units.some((u) => inspectUnicodeScalars(u).scalarStatus !== 'observed')) {
        throw new RangeError('States must contain valid Unicode scalars');
    }
    const total = Math.max(0, units.length - 1),
        ids = new Map(),
        states = [],
        edges = new Map();
    if (!Number.isSafeInteger(total)) {
        throw new RangeError('Transition count exceeds the safe integer limit');
    }
    let previous = null;
    for (const unit of units) {
        if (!ids.has(unit)) {
            ids.set(unit, states.length);
            states.push({ id: states.length, unit, outgoingCount: 0 });
        }
        const current = ids.get(unit);
        if (previous !== null) {
            states[previous].outgoingCount++;
            const key = `${previous}:${current}`;
            if (!edges.has(key)) edges.set(key, { source: previous, target: current, count: 0 });
            edges.get(key).count++;
        }
        previous = current;
    }
    let value = total ? 0 : null;
    const outputEdges = [];
    for (const edge of edges.values()) {
        const probability = edge.count / states[edge.source].outgoingCount;
        outputEdges.push({ ...edge, probability });
        value -= (edge.count / total) * Math.log2(probability);
    }
    for (const state of states) state.startProportion = total ? state.outgoingCount / total : null;
    return {
        kind: total ? 'observed' : 'unavailable',
        value,
        reason: total ? null : 'No transitions supplied',
        unitCount: units.length,
        totalCount: total,
        states,
        edges: outputEdges,
        unit: 'bits per transition',
        smoothing: 'none',
    };
}
export const transition_entropy_from_states = transitionEntropyFromStates;

/** Additive smoothing of caller-supplied nonnegative cue weights. */
export function smoothedDistribution(weights, alpha) {
    if (
        !Array.isArray(weights) ||
        [...weights, alpha].some((x) => typeof x !== 'number' || !Number.isFinite(x) || x < 0)
    ) {
        throw new RangeError('Weights and alpha must be finite nonnegative numbers');
    }
    let evidenceScale = 0;
    for (const x of weights) evidenceScale = Math.max(evidenceScale, x);
    let evidenceSum = 0;
    if (evidenceScale) for (const x of weights) evidenceSum += x / evidenceScale;
    const scale = Math.max(evidenceScale, alpha),
        probabilities = Array(weights.length).fill(null),
        underflow = [];
    let denominator = null,
        reason = evidenceScale ? null : 'No cue evidence';
    if (evidenceScale) {
        const nums = weights.map((x) => {
            const adjusted = x + alpha;
            return Number.isFinite(adjusted) ? adjusted / scale : x / scale + alpha / scale;
        });
        denominator = nums.reduce((a, b) => a + b, 0);
        nums.forEach((num, i) => {
            const p = num / denominator;
            if (p === 0 && (weights[i] > 0 || alpha > 0)) underflow.push(i);
            else probabilities[i] = p;
        });
        if (underflow.length) reason = 'Positive probabilities underflow binary64';
    }
    return {
        kind: reason === null ? 'observed' : 'unavailable',
        reason,
        probabilities,
        underflowIndices: underflow,
        weights,
        alpha,
        classCount: weights.length,
        evidenceScale,
        scaledEvidenceTotal: evidenceSum,
        normalizationScale: scale,
        scaledDenominator: denominator,
        unit: 'probability',
    };
}
export const smoothed_distribution = smoothedDistribution;
