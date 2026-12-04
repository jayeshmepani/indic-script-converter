"""Unsmoothed pointwise mutual information from a common event sample."""

import math


def pointwise_mutual_information(joint: int, x_count: int, y_count: int, total: int) -> dict:
    """Return PMI in bits; counts refer to the same declared event population."""
    counts = (joint, x_count, y_count, total)
    if any(type(n) is not int or n < 0 or n > 9007199254740991 for n in counts):
        raise ValueError('Counts must be safe nonnegative integers')
    if (
        x_count > total
        or y_count > total
        or joint > min(x_count, y_count)
        or joint < x_count - (total - y_count)
    ):
        raise ValueError('Counts do not describe a valid joint event table')
    value = math.log2(joint / x_count) - math.log2(y_count / total) if joint else None
    return {
        'kind': 'observed' if joint else 'unavailable',
        'value': value,
        'reason': None if joint else 'PMI is not finite without positive joint count',
        'jointCount': joint,
        'xCount': x_count,
        'yCount': y_count,
        'totalCount': total,
        'unit': 'bits',
        'smoothing': 'none',
    }


def conditional_entropy(counts: list[list[int]]) -> dict:
    """H(Y|X) in bits for a rectangular X-by-Y joint-count table."""
    if not isinstance(counts, list) or any(not isinstance(row, list) for row in counts):
        raise ValueError('Counts must be a rectangular list of rows')
    width = len(counts[0]) if counts else 0
    if any(len(row) != width for row in counts):
        raise ValueError('Counts must be rectangular')
    total = 0
    row_totals = []
    for row in counts:
        row_total = 0
        for n in row:
            if type(n) is not int or n < 0 or n > 9007199254740991 - total:
                raise ValueError('Counts must be nonnegative safe integers with a safe total')
            total += n
            row_total += n
        row_totals.append(row_total)
    value = (
        sum(
            -(n / total) * math.log2(n / row_total)
            for row, row_total in zip(counts, row_totals, strict=True)
            for n in row
            if n
        )
        if total
        else None
    )
    return {
        'kind': 'observed' if total else 'unavailable',
        'value': value,
        'reason': None if total else 'Joint sample is empty',
        'totalCount': total,
        'rowTotals': row_totals,
        'unit': 'bits',
        'smoothing': 'none',
    }


def mutual_information(counts: list[list[int]]) -> dict:
    """I(X;Y) = H(Y) - H(Y|X) for caller-supplied joint counts."""
    report = conditional_entropy(counts)
    total = report['totalCount']
    columns = [sum(row[i] for row in counts) for i in range(len(counts[0]) if counts else 0)]
    entropy = -sum((n / total) * math.log2(n / total) for n in columns if n) if total else None
    return {
        'kind': report['kind'],
        'value': entropy - report['value'] if total else None,
        'reason': report['reason'],
        'totalCount': total,
        'rowTotals': report['rowTotals'],
        'columnTotals': columns,
        'entropyY': entropy,
        'conditionalEntropyYGivenX': report['value'],
        'unit': 'bits',
        'smoothing': 'none',
    }


def jensen_shannon_divergence(p_counts: list[int], q_counts: list[int]) -> dict:
    """Jensen-Shannon divergence of two empirical distributions, in bits."""
    report = conditional_entropy([p_counts, q_counts])
    p_total, q_total = report['rowTotals']
    hp = hq = hm = value = None
    if p_total and q_total:
        p = [n / p_total for n in p_counts]
        q = [n / q_total for n in q_counts]

        def entropy(values):
            return -sum(x * math.log2(x) for x in values if x)

        hp, hq = entropy(p), entropy(q)
        hm = entropy([(a + b) / 2 for a, b in zip(p, q, strict=True)])
        value = hm - (hp + hq) / 2
    return {
        'kind': 'observed' if value is not None else 'unavailable',
        'reason': None if value is not None else 'Both samples require positive evidence',
        'value': value,
        'pCounts': p_counts,
        'qCounts': q_counts,
        'pTotal': p_total,
        'qTotal': q_total,
        'entropyP': hp,
        'entropyQ': hq,
        'entropyMixture': hm,
        'unit': 'bits',
        'smoothing': 'none',
    }


def surprisal_perplexity(probabilities: list[float]) -> dict:
    """Score supplied conditional probabilities; model and tokenization are caller-defined."""
    if not isinstance(probabilities, list) or any(
        type(p) not in (int, float) or not math.isfinite(p) or p < 0 or p > 1 for p in probabilities
    ):
        raise ValueError('Probabilities must be finite numbers in [0, 1]')
    values = [-math.log2(p) if p > 0 else None for p in probabilities]
    zero_count = sum(p == 0 for p in probabilities)
    value = None
    reason = 'No conditional probabilities supplied' if not probabilities else None
    if zero_count:
        reason = 'Zero probability implies infinite perplexity'
    elif probabilities:
        try:
            value = math.exp(sum(-math.log(p) / len(probabilities) for p in probabilities))
        except OverflowError:
            reason = 'Perplexity exceeds the finite numeric range'
        if value is not None and not math.isfinite(value):
            value = None
            reason = 'Perplexity exceeds the finite numeric range'
    return {
        'kind': 'observed' if value is not None else 'unavailable',
        'value': value,
        'reason': reason,
        'surprisalBits': values,
        'count': len(probabilities),
        'zeroProbabilityCount': zero_count,
        'probabilities': probabilities,
    }


def transition_entropy(counts: list[list[int]]) -> dict:
    """First-order transition entropy from a square state-by-state count matrix."""
    report = conditional_entropy(counts)
    n = len(counts)
    if any(len(row) != n for row in counts):
        raise ValueError('Transition-count matrix must be square')
    total = report['totalCount']
    rows = report['rowTotals']
    return {
        'kind': report['kind'],
        'value': report['value'],
        'reason': None if total else 'No transitions supplied',
        'totalCount': total,
        'rowTotals': rows,
        'counts': counts,
        'startProportions': [row / total if total else None for row in rows],
        'transitionProbabilities': [
            [value / rows[i] if rows[i] else None for value in row] for i, row in enumerate(counts)
        ],
        'unit': 'bits per transition',
        'smoothing': 'none',
    }


def transition_entropy_from_states(units: list[str]) -> dict:
    """Count directed adjacent transitions in a caller-supplied state sequence."""
    from ..text_inspection import inspect_unicode_scalars

    if not isinstance(units, list) or any(not isinstance(u, str) for u in units):
        raise TypeError('Expected a list of strings')
    if any(inspect_unicode_scalars(u)['scalarStatus'] != 'observed' for u in units):
        raise ValueError('States must contain valid Unicode scalars')
    total = max(0, len(units) - 1)
    if total > 9007199254740991:
        raise ValueError('Transition count exceeds the safe integer limit')
    ids = {}
    states = []
    edges = {}
    previous = None
    for unit in units:
        if unit not in ids:
            ids[unit] = len(states)
            states.append({'id': len(states), 'unit': unit, 'outgoingCount': 0})
        current = ids[unit]
        if previous is not None:
            states[previous]['outgoingCount'] += 1
            key = (previous, current)
            edges[key] = edges.get(key, 0) + 1
        previous = current
    output_edges = []
    value = 0.0 if total else None
    for (source, target), count in edges.items():
        probability = count / states[source]['outgoingCount']
        output_edges.append(
            {'source': source, 'target': target, 'count': count, 'probability': probability}
        )
        value -= (count / total) * math.log2(probability)
    for state in states:
        state['startProportion'] = state['outgoingCount'] / total if total else None
    return {
        'kind': 'observed' if total else 'unavailable',
        'value': value,
        'reason': None if total else 'No transitions supplied',
        'unitCount': len(units),
        'totalCount': total,
        'states': states,
        'edges': output_edges,
        'unit': 'bits per transition',
        'smoothing': 'none',
    }


def smoothed_distribution(weights: list[float], alpha: float) -> dict:
    """Apply symmetric additive smoothing only when positive cue evidence exists."""
    if not isinstance(weights, list):
        raise TypeError('Weights must be a list of finite nonnegative numbers')
    for x in [*weights, alpha]:
        if type(x) not in (int, float):
            raise TypeError('Weights and alpha must be finite nonnegative numbers')
        try:
            finite = math.isfinite(x)
        except OverflowError as error:
            raise ValueError('Weights and alpha must be finite nonnegative numbers') from error
        if not finite or x < 0:
            raise ValueError('Weights and alpha must be finite nonnegative numbers')
    evidence_scale = max(weights, default=0.0)
    evidence_sum = sum(x / evidence_scale for x in weights) if evidence_scale else 0.0
    scale = max(evidence_scale, alpha)
    probabilities = [None] * len(weights)
    underflow = []
    denominator = None
    reason = 'No cue evidence' if not evidence_scale else None
    if evidence_scale:
        numerators = []
        for x in weights:
            adjusted = float(x) + float(alpha)
            numerators.append(
                adjusted / scale if math.isfinite(adjusted) else x / scale + alpha / scale
            )
        denominator = sum(numerators)
        for i, numerator in enumerate(numerators):
            probability = numerator / denominator
            if probability == 0 and (weights[i] > 0 or alpha > 0):
                underflow.append(i)
            else:
                probabilities[i] = probability
        if underflow:
            reason = 'Positive probabilities underflow binary64'
    return {
        'kind': 'observed' if reason is None else 'unavailable',
        'reason': reason,
        'probabilities': probabilities,
        'underflowIndices': underflow,
        'weights': weights,
        'alpha': alpha,
        'classCount': len(weights),
        'evidenceScale': evidence_scale,
        'scaledEvidenceTotal': evidence_sum,
        'normalizationScale': scale,
        'scaledDenominator': denominator,
        'unit': 'probability',
    }
