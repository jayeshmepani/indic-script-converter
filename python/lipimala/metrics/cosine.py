"""Cosine similarity for supplied finite feature vectors."""

import math


def weighted_mean_vector(vectors: list[list[float]], weights: list[float]) -> dict:
    """Average finite vectors with nonnegative caller-supplied weights."""
    if (
        not isinstance(vectors, list)
        or not isinstance(weights, list)
        or len(vectors) != len(weights)
    ):
        raise ValueError('Expected equally sized vector and weight lists')
    if any(not isinstance(row, list) for row in vectors):
        raise ValueError('Vectors must be lists')
    dimension = len(vectors[0]) if vectors else 0
    if any(len(row) != dimension for row in vectors):
        raise ValueError('Vector dimensions must match')
    for value in [*weights, *(x for row in vectors for x in row)]:
        if type(value) not in (int, float):
            raise ValueError('Values must be finite numbers')
        try:
            finite = math.isfinite(value)
        except OverflowError as error:
            raise ValueError('Values must be finite numbers') from error
        if not finite:
            raise ValueError('Values must be finite numbers')
    if any(w < 0 for w in weights):
        raise ValueError('Weights must be nonnegative')
    scale = max(weights, default=0)
    scaled_weight_sum = sum(w / scale for w in weights) if scale else 0.0
    means, dimension_scales, numerators = None, [], []
    reason = (
        'No positive weight' if not scale else 'No vector dimensions' if not dimension else None
    )
    if reason is None and any(w and w / scale == 0 for w in weights):
        reason = 'Scaled nonzero contribution underflows binary64'
    if reason is None:
        means = []
        for j in range(dimension):
            value_scale = max(abs(row[j]) for row, w in zip(vectors, weights, strict=True) if w)
            numerator = 0.0
            correction = 0.0
            if value_scale:
                for row, w in zip(vectors, weights, strict=True):
                    if w and row[j]:
                        term = (w / scale) * (row[j] / value_scale)
                        if term == 0:
                            reason = 'Scaled nonzero contribution underflows binary64'
                            break
                        updated = numerator + term
                        correction += (
                            (numerator - updated) + term
                            if abs(numerator) >= abs(term)
                            else (term - updated) + numerator
                        )
                        numerator = updated
            numerator += correction
            if reason is not None or (numerator and numerator / scaled_weight_sum == 0):
                reason = 'Scaled nonzero contribution underflows binary64'
                means = None
                break
            mean = (numerator / scaled_weight_sum) * value_scale
            if numerator and mean == 0:
                reason = 'Scaled nonzero contribution underflows binary64'
                means = None
                break
            means.append(mean)
            dimension_scales.append(value_scale)
            numerators.append(numerator)
        if means is not None and any(not math.isfinite(x) for x in means):
            means = None
            reason = 'Computed result exceeds finite binary64 range'
    return {
        'kind': 'observed' if reason is None else 'unavailable',
        'reason': reason,
        'value': means,
        'vectorCount': len(vectors),
        'dimension': dimension,
        'weights': weights,
        'weightScale': scale,
        'scaledWeightSum': scaled_weight_sum,
        'dimensionScales': dimension_scales,
        'scaledNumerators': numerators,
        'unit': 'caller-supplied feature vector',
    }


def cosine_similarity(left: list[float], right: list[float]) -> dict:
    """Compute cosine with per-vector scaling to reduce overflow."""
    if not isinstance(left, list) or not isinstance(right, list):
        raise TypeError('Expected two lists of finite numbers')
    if len(left) != len(right):
        raise ValueError('Vector dimensions must match')
    for x in left + right:
        if type(x) not in (int, float):
            raise TypeError('Expected two lists of finite numbers')
        try:
            valid = math.isfinite(x)
        except OverflowError as error:
            raise ValueError('Vector elements must be finite binary64 numbers') from error
        if not valid:
            raise ValueError('Vector elements must be finite binary64 numbers')
    a = max((abs(x) for x in left), default=0)
    b = max((abs(x) for x in right), default=0)
    valid = a != 0 and b != 0
    dot = norm_a = norm_b = None
    if valid:
        dot = norm_a = norm_b = 0.0
        for x, y in zip(left, right, strict=True):
            xx, yy = x / a, y / b
            dot += xx * yy
            norm_a += xx * xx
            norm_b += yy * yy
    return {
        'kind': 'observed' if valid else 'unavailable',
        'value': dot / math.sqrt(norm_a * norm_b) if valid else None,
        'reason': None if valid else 'A vector has zero norm',
        'dimension': len(left),
        'scaledDot': dot,
        'scaledNormSquaredLeft': norm_a,
        'scaledNormSquaredRight': norm_b,
        'scaleLeft': a,
        'scaleRight': b,
        'unit': 'caller-supplied feature vector',
    }


def comparator_novelty(target: list[float], comparators: list[list[float]]) -> dict:
    """Compare a target to every supplied vector using cosine similarity."""
    if not isinstance(comparators, list):
        raise TypeError('Expected a list of comparator vectors')
    target_status = cosine_similarity(target, target)
    pairs = [cosine_similarity(target, vector) for vector in comparators]
    reason = (
        'No comparator vectors supplied'
        if not pairs
        else 'A vector has zero norm'
        if target_status['kind'] != 'observed' or any(p['kind'] != 'observed' for p in pairs)
        else None
    )
    maximum = max((p['value'] for p in pairs), default=None) if reason is None else None
    return {
        'kind': 'observed' if reason is None else 'unavailable',
        'reason': reason,
        'maximumSimilarity': maximum,
        'rawDistance': 1 - maximum if maximum is not None else None,
        'boundedNovelty': 1 - (1 + maximum) / 2 if maximum is not None else None,
        'comparatorCount': len(pairs),
        'comparisons': pairs,
        'unit': 'caller-supplied feature vector',
    }


def adjacent_cohesion(vectors: list[list[float]]) -> dict:
    """Average cosine similarity across every adjacent vector pair."""
    if not isinstance(vectors, list):
        raise TypeError('Expected a list of vectors')
    for vector in vectors:
        cosine_similarity(vector, vector)
    comparisons = [cosine_similarity(vectors[i], vectors[i + 1]) for i in range(len(vectors) - 1)]
    reason = (
        'At least two vectors required'
        if len(vectors) < 2
        else 'A vector has zero norm'
        if any(p['kind'] != 'observed' for p in comparisons)
        else None
    )
    numerator = sum(p['value'] for p in comparisons) if reason is None else None
    return {
        'kind': 'observed' if reason is None else 'unavailable',
        'value': numerator / len(comparisons) if numerator is not None else None,
        'reason': reason,
        'numerator': numerator,
        'denominator': len(comparisons),
        'vectorCount': len(vectors),
        'comparisons': comparisons,
        'unit': 'adjacent vector pair',
    }


def burrows_delta(left: list[float], right: list[float]) -> dict:
    """Mean absolute difference of equally ordered, already standardized features."""
    if not isinstance(left, list) or not isinstance(right, list):
        raise TypeError('Expected two lists of finite numbers')
    if len(left) != len(right):
        raise ValueError('Vector dimensions must match')
    for x in left + right:
        if type(x) not in (int, float):
            raise TypeError('Expected two lists of finite numbers')
        try:
            finite = math.isfinite(x)
        except OverflowError as error:
            raise ValueError('Vector elements must be finite binary64 numbers') from error
        if not finite:
            raise ValueError('Vector elements must be finite binary64 numbers')
    n = len(left)
    if not n:
        return {
            'kind': 'unavailable',
            'value': None,
            'reason': 'No common features',
            'dimension': 0,
            'scale': None,
            'scaledMean': None,
            'scaledByHalf': False,
            'unit': 'standardized feature',
        }
    a = [float(x) for x in left]
    b = [float(x) for x in right]
    diffs = [abs(x - y) for x, y in zip(a, b, strict=True)]
    half = any(not math.isfinite(d) for d in diffs)
    if half:
        diffs = [abs(x / 2 - y / 2) for x, y in zip(a, b, strict=True)]
    scale = max(diffs)
    mean = sum((d / scale) / n for d in diffs) if scale else 0.0
    value = scale * mean
    if half:
        value *= 2
    if not math.isfinite(value):
        value = None
    return {
        'kind': 'observed' if value is not None else 'unavailable',
        'value': value,
        'reason': None if value is not None else 'Delta exceeds the finite numeric range',
        'dimension': n,
        'scale': scale,
        'scaledMean': mean,
        'scaledByHalf': half,
        'unit': 'standardized feature',
    }
