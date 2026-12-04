function ratio(numerator, denominator, reason) {
    return {
        kind: denominator ? 'observed' : 'unavailable',
        value: denominator ? numerator / denominator : null,
        reason: denominator ? null : reason,
        numerator,
        denominator,
    };
}

/** Binary item accuracy and positive-class precision, recall, and F1. */
export function binaryClassificationMetrics(expected, predicted) {
    if (
        !Array.isArray(expected) ||
        !Array.isArray(predicted) ||
        [...expected, ...predicted].some((x) => x !== null && typeof x !== 'boolean')
    ) {
        throw new TypeError('Expected two arrays of booleans or null labels');
    }
    if (expected.length !== predicted.length) {
        throw new RangeError('Label arrays must have equal length');
    }
    let tp = 0,
        fp = 0,
        fn = 0,
        tn = 0;
    for (let i = 0; i < expected.length; i += 1) {
        const actual = expected[i],
            guess = predicted[i];
        if (actual === null || guess === null) continue;
        if (actual && guess) tp += 1;
        else if (guess) fp += 1;
        else if (actual) fn += 1;
        else tn += 1;
    }
    const evaluated = tp + fp + fn + tn;
    const f1Numerator = 2 * tp,
        f1Denominator = 2 * tp + fp + fn;
    const f1 =
        tp + fp === 0 || tp + fn === 0
            ? {
                  kind: 'unavailable',
                  value: null,
                  reason: 'Precision or recall is unavailable',
                  numerator: f1Numerator,
                  denominator: f1Denominator,
              }
            : ratio(f1Numerator, f1Denominator, 'No positive labels or predictions');
    return {
        unit: 'item',
        totalItems: expected.length,
        evaluatedItems: evaluated,
        excludedItems: expected.length - evaluated,
        truePositive: tp,
        falsePositive: fp,
        falseNegative: fn,
        trueNegative: tn,
        accuracy: ratio(tp + tn, evaluated, 'No evaluable items'),
        precision: ratio(tp, tp + fp, 'No predicted positives'),
        recall: ratio(tp, tp + fn, 'No positive reference labels'),
        f1,
    };
}
export const binary_classification_metrics = binaryClassificationMetrics;

/** Compare unique caller-selected Unicode scalar boundary offsets. */
export function boundaryMetrics(reference, predicted) {
    if (!Array.isArray(reference) || !Array.isArray(predicted)) {
        throw new TypeError('Expected two arrays of scalar boundary offsets');
    }
    for (const offsets of [reference, predicted]) {
        if (Array.from(offsets).some((x) => !Number.isSafeInteger(x) || x < 0)) {
            throw new RangeError('Offsets must be nonnegative safe integers');
        }
        if (new Set(offsets).size !== offsets.length) {
            throw new RangeError('Boundary offsets must be unique');
        }
    }
    const ref = new Set(reference),
        pred = new Set(predicted);
    let tp = 0;
    for (const offset of pred) {
        if (ref.has(offset)) tp += 1;
    }
    const fp = pred.size - tp,
        fn = ref.size - tp;
    const f1Num = 2 * tp,
        f1Den = 2 * tp + fp + fn;
    const f1 =
        !pred.size || !ref.size
            ? {
                  kind: 'unavailable',
                  value: null,
                  reason: 'Precision or recall is unavailable',
                  numerator: f1Num,
                  denominator: f1Den,
              }
            : ratio(f1Num, f1Den, 'No boundaries');
    return {
        unit: 'Unicode scalar boundary',
        referenceCount: ref.size,
        predictedCount: pred.size,
        truePositive: tp,
        falsePositive: fp,
        falseNegative: fn,
        precision: ratio(tp, pred.size, 'No predicted boundaries'),
        recall: ratio(tp, ref.size, 'No reference boundaries'),
        f1,
    };
}
export const boundary_metrics = boundaryMetrics;

/** Mean squared probability error for evaluable binary outcomes. */
export function brierScore(expected, probabilities) {
    if (!Array.isArray(expected) || !Array.isArray(probabilities)) {
        throw new TypeError('Expected two arrays of labels and probabilities');
    }
    if (Array.from(expected).some((x) => x !== null && typeof x !== 'boolean')) {
        throw new TypeError('Labels must be booleans or null');
    }
    if (
        Array.from(probabilities).some(
            (x) => x !== null && (typeof x !== 'number' || !Number.isFinite(x) || x < 0 || x > 1),
        )
    ) {
        throw new RangeError('Probabilities must be finite numbers in [0, 1] or null');
    }
    if (expected.length !== probabilities.length) {
        throw new RangeError('Arrays must have equal length');
    }
    let squaredError = 0;
    let evaluated = 0;
    for (let i = 0; i < expected.length; i += 1) {
        if (expected[i] === null || probabilities[i] === null) continue;
        const difference = probabilities[i] - (expected[i] ? 1 : 0);
        squaredError += difference * difference;
        evaluated += 1;
    }
    return {
        kind: evaluated ? 'observed' : 'unavailable',
        value: evaluated ? squaredError / evaluated : null,
        reason: evaluated ? null : 'No evaluable items',
        numerator: squaredError,
        denominator: evaluated,
        totalItems: expected.length,
        excludedItems: expected.length - evaluated,
        unit: 'item',
    };
}
export const brier_score = brierScore;

/** Compare complete patterns exactly; null pairs are excluded. */
export function exactPatternMatch(reference, predicted) {
    if (!Array.isArray(reference) || !Array.isArray(predicted)) {
        throw new TypeError('Expected two arrays of strings or null patterns');
    }
    if ([...reference, ...predicted].some((x) => x !== null && typeof x !== 'string')) {
        throw new TypeError('Patterns must be strings or null');
    }
    if (reference.length !== predicted.length) {
        throw new RangeError('Pattern arrays must have equal length');
    }
    let evaluated = 0;
    let matches = 0;
    for (let i = 0; i < reference.length; i += 1) {
        if (reference[i] === null || predicted[i] === null) continue;
        evaluated += 1;
        if (reference[i] === predicted[i]) matches += 1;
    }
    return {
        ...ratio(matches, evaluated, 'No evaluable patterns'),
        unit: 'pattern',
        totalItems: reference.length,
        excludedItems: reference.length - evaluated,
    };
}
export const exact_pattern_match = exactPatternMatch;

/** Micro/macro F1 from a square single-label confusion matrix. */
export function multiclassConfusionMetrics(matrix) {
    if (!Array.isArray(matrix) || Array.from(matrix).some((row) => !Array.isArray(row))) {
        throw new TypeError('Expected a square array of count rows');
    }
    const n = matrix.length;
    if (matrix.some((row) => row.length !== n)) {
        throw new RangeError('Confusion matrix must be square');
    }
    let total = 0;
    const support = Array(n).fill(0),
        predicted = Array(n).fill(0);
    matrix.forEach((row, i) => {
        for (let j = 0; j < n; j++) {
            const count = row[j];
            if (
                !Number.isSafeInteger(count) ||
                count < 0 ||
                count > Number.MAX_SAFE_INTEGER - total
            ) {
                throw new RangeError('Counts must be nonnegative safe integers with a safe total');
            }
            total += count;
            support[i] += count;
            predicted[j] += count;
        }
    });
    let correct = 0;
    const classes = matrix.map((row, i) => {
        const tp = row[i],
            pred = predicted[i],
            ref = support[i];
        correct += tp;
        return {
            index: i,
            truePositive: tp,
            falsePositive: pred - tp,
            falseNegative: ref - tp,
            support: ref,
            predicted: pred,
            precision: pred ? tp / pred : null,
            recall: ref ? tp / ref : null,
            f1: ref && pred ? tp / (ref / 2 + pred / 2) : null,
        };
    });
    const complete = n > 0 && classes.every((c) => c.f1 !== null);
    const macro = complete ? classes.reduce((sum, c) => sum + c.f1 / n, 0) : null;
    return {
        unit: 'item',
        matrix,
        classCount: n,
        totalCount: total,
        correctCount: correct,
        classes,
        microF1: {
            kind: total ? 'observed' : 'unavailable',
            value: total ? correct / total : null,
            reason: total ? null : 'No evaluated items',
        },
        macroF1: {
            kind: complete ? 'observed' : 'unavailable',
            value: macro,
            reason: complete
                ? null
                : n === 0
                  ? 'No declared classes'
                  : 'At least one declared class has undefined F1',
        },
    };
}
export const multiclass_confusion_metrics = multiclassConfusionMetrics;
