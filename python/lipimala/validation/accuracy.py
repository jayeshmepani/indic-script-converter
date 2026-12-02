"""Binary classification accuracy from caller-supplied item labels."""


def _ratio(numerator: int, denominator: int, reason: str) -> dict:
    return {
        'kind': 'observed' if denominator else 'unavailable',
        'value': numerator / denominator if denominator else None,
        'reason': None if denominator else reason,
        'numerator': numerator,
        'denominator': denominator,
    }


def binary_classification_metrics(
    expected: list[bool | None], predicted: list[bool | None]
) -> dict:
    """Compute item accuracy and positive-class precision, recall, and F1.

    Pairs containing null are excluded and reported. F1 is unavailable if
    either precision or recall is undefined; when both are defined and zero,
    F1 is zero using the standard equivalent count formula.
    """
    if (
        not isinstance(expected, list)
        or not isinstance(predicted, list)
        or any(item is not None and type(item) is not bool for item in expected + predicted)
    ):
        raise TypeError('Expected two lists of booleans or null labels')
    if len(expected) != len(predicted):
        raise ValueError('Label lists must have equal length')
    tp = fp = fn = tn = 0
    for actual, guess in zip(expected, predicted, strict=True):
        if actual is None or guess is None:
            continue
        if actual and guess:
            tp += 1
        elif guess:
            fp += 1
        elif actual:
            fn += 1
        else:
            tn += 1
    total = len(expected)
    evaluated = tp + fp + fn + tn
    f1_numerator, f1_denominator = 2 * tp, 2 * tp + fp + fn
    f1 = _ratio(f1_numerator, f1_denominator, 'No positive labels or predictions')
    if tp + fp == 0 or tp + fn == 0:
        f1 = {
            'kind': 'unavailable',
            'value': None,
            'reason': 'Precision or recall is unavailable',
            'numerator': f1_numerator,
            'denominator': f1_denominator,
        }
    return {
        'unit': 'item',
        'totalItems': total,
        'evaluatedItems': evaluated,
        'excludedItems': total - evaluated,
        'truePositive': tp,
        'falsePositive': fp,
        'falseNegative': fn,
        'trueNegative': tn,
        'accuracy': _ratio(tp + tn, evaluated, 'No evaluable items'),
        'precision': _ratio(tp, tp + fp, 'No predicted positives'),
        'recall': _ratio(tp, tp + fn, 'No positive reference labels'),
        'f1': f1,
    }
