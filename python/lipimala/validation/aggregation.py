"""Weighted aggregation over caller-supplied feature utilities."""

import math
import sys

_KINDS = ('observed', 'N/A', 'unavailable', 'uncertain')


def aggregate_feature_utilities(
    features: list[dict], mandatory_constraints: list[str] | None = None
) -> dict:
    """Aggregate [0, 1] utilities at 70% applicable weight coverage.

    Every feature supplies a kind, weight, and nullable value. Mandatory
    constraint states describe evaluability independently of feature weights.
    The caller supplies the utility transformation and reference provenance.
    """
    if mandatory_constraints is None:
        mandatory_constraints = []
    if not isinstance(features, list) or not isinstance(mandatory_constraints, list):
        raise TypeError('Expected lists of features and mandatory constraint states')
    if any(kind not in _KINDS for kind in mandatory_constraints):
        raise ValueError('Unknown mandatory constraint state')
    applicable = []
    for feature in features:
        if not isinstance(feature, dict) or not {'kind', 'weight', 'value'} <= feature.keys():
            raise ValueError('Features require kind, weight and value')
        kind, weight, value = feature['kind'], feature['weight'], feature['value']
        if kind not in _KINDS:
            raise ValueError('Unknown feature state')
        if type(weight) not in (int, float) or not 0 <= weight <= sys.float_info.max:
            raise ValueError('Weights must be finite nonnegative numbers')
        if kind == 'observed':
            if type(value) not in (int, float) or not 0 <= value <= 1:
                raise ValueError('Observed utilities must be numbers in [0, 1]')
        elif value is not None:
            raise ValueError('Missing utilities must have a null value')
        if kind != 'N/A':
            applicable.append((float(weight), value))
    # Use original weights in normal ranges. Rescale uniformly when their
    # sum overflows or all positive weights are subnormal.
    total = 0.0
    largest = 0.0
    for weight, _ in applicable:
        total += weight
        largest = max(largest, weight)
    scale = (
        largest if largest and (not math.isfinite(total) or largest < sys.float_info.min) else 1.0
    )
    applicable_weight = observed_weight = numerator = 0.0
    for weight, value in applicable:
        weight /= scale
        applicable_weight += weight
        if value is not None:
            observed_weight += weight
            numerator += weight * value
    coverage = observed_weight / applicable_weight if applicable_weight else None
    blocked = [i for i, kind in enumerate(mandatory_constraints) if kind != 'observed']
    if blocked:
        reason = 'Mandatory constraints could not be evaluated'
    elif coverage is None:
        reason = 'No positive applicable weight'
    elif coverage < 0.7:
        reason = 'Observed weight coverage is below 70%'
    else:
        reason = None
    return {
        'kind': 'observed' if reason is None else 'unavailable',
        'value': numerator / observed_weight if reason is None else None,
        'reason': reason,
        'coverage': coverage,
        'numerator': numerator,
        'observedWeight': observed_weight,
        'applicableWeight': applicable_weight,
        'weightScale': scale,
        'unevaluatedMandatoryIndices': blocked,
    }
