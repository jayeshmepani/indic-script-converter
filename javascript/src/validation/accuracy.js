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
