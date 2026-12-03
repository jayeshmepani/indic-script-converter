"""Agreement between two independent nominal raters."""


def cohen_kappa(rater_a: list[str | None], rater_b: list[str | None]) -> dict:
    """Compute nominal Cohen's kappa over aligned, complete rating pairs.

    Labels are compared as supplied. Confusion entries list the nonzero
    cells in first occurrence order, indexed into the returned labels.
    """
    if not isinstance(rater_a, list) or not isinstance(rater_b, list):
        raise TypeError('Expected two lists of string labels or null')
    if len(rater_a) != len(rater_b):
        raise ValueError('Rating lists must have equal length')

    indices: dict[str, int] = {}
    counts_a: list[int] = []
    counts_b: list[int] = []
    cells: dict[tuple[int, int], int] = {}
    evaluated = agreements = 0
    for a, b in zip(rater_a, rater_b, strict=True):
        if any(label is not None and not isinstance(label, str) for label in (a, b)):
            raise TypeError('Ratings must be strings or null')
        if a is None or b is None:
            continue
        for label in (a, b):
            if label not in indices:
                indices[label] = len(indices)
                counts_a.append(0)
                counts_b.append(0)
        row, col = indices[a], indices[b]
        counts_a[row] += 1
        counts_b[col] += 1
        cells[row, col] = cells.get((row, col), 0) + 1
        agreements += a == b
        evaluated += 1

    observed_agreement = expected_agreement = numerator = denominator = value = None
    if evaluated:
        observed_agreement = agreements / evaluated
        expected_agreement = 0.0
        for count_a, count_b in zip(counts_a, counts_b, strict=True):
            expected_agreement += (count_a / evaluated) * (count_b / evaluated)
        numerator = observed_agreement - expected_agreement
        denominator = 1 - expected_agreement
        if denominator:
            value = numerator / denominator

    reason = None
    if not evaluated:
        reason = 'No complete rating pairs'
    elif value is None:
        reason = 'Expected agreement is one'
    return {
        'kind': 'observed' if value is not None else 'unavailable',
        'value': value,
        'reason': reason,
        'unit': 'item',
        'totalItems': len(rater_a),
        'evaluatedItems': evaluated,
        'excludedItems': len(rater_a) - evaluated,
        'coverage': evaluated / len(rater_a) if rater_a else None,
        'agreementCount': agreements,
        'observedAgreement': observed_agreement,
        'expectedAgreement': expected_agreement,
        'numerator': numerator,
        'denominator': denominator,
        'labels': list(indices),
        'raterACounts': counts_a,
        'raterBCounts': counts_b,
        'confusion': [
            {'row': row, 'column': col, 'count': count} for (row, col), count in cells.items()
        ],
    }


def weighted_cohen_kappa(
    rater_a: list[str | None],
    rater_b: list[str | None],
    order: list[str],
    weighting: str,
) -> dict:
    """Compute weighted ordinal kappa with linear or quadratic disagreement."""
    if (
        not isinstance(order, list)
        or len(order) < 2
        or any(not isinstance(label, str) for label in order)
        or len(set(order)) != len(order)
    ):
        raise ValueError('Expected at least two distinct ordered string labels')
    if weighting not in ('linear', 'quadratic'):
        raise ValueError('Weighting must be linear or quadratic')
    nominal = cohen_kappa(rater_a, rater_b)
    ranks = {label: i for i, label in enumerate(order)}
    if any(label not in ranks for label in nominal['labels']):
        raise ValueError('Complete rating pairs must use declared labels')

    def penalty(row: int, column: int) -> float:
        distance = abs(positions[row] - positions[column]) / (len(order) - 1)
        return distance * distance if weighting == 'quadratic' else distance

    n = nominal['evaluatedItems']
    observed = expected = value = None
    if n:
        positions = [ranks[label] for label in nominal['labels']]
        observed = 0.0
        for cell in nominal['confusion']:
            observed += (cell['count'] / n) * penalty(cell['row'], cell['column'])
        expected = 0.0
        for row, count_a in enumerate(nominal['raterACounts']):
            for column, count_b in enumerate(nominal['raterBCounts']):
                expected += ((count_a / n) * (count_b / n)) * penalty(row, column)
        if expected > 0:
            value = 1 - observed / expected

    return {
        'kind': 'observed' if value is not None else 'unavailable',
        'value': value,
        'reason': (
            'No complete rating pairs'
            if not n
            else 'Expected weighted disagreement is zero'
            if value is None
            else None
        ),
        'weighting': weighting,
        'categoryOrder': list(order),
        'observedDisagreement': observed,
        'expectedDisagreement': expected,
        'nominal': nominal,
    }
