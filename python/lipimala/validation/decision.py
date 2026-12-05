"""Three-valued decisions over caller-supplied candidate match costs."""

import math


def candidate_decision(costs: list[float]) -> dict:
    """Classify exact-zero costs for all plausible candidate pronunciations.

    Each supplied cost must be the minimum against the licensed templates for
    one candidate. The caller is responsible for completeness and licensing.
    """
    if not isinstance(costs, list):
        raise TypeError('Expected a list of candidate costs')
    if any(
        type(x) not in (int, float) or x < 0 or x > 1.7976931348623157e308 or not math.isfinite(x)
        for x in costs
    ):
        raise ValueError('Costs must be finite nonnegative numbers')
    n = len(costs)
    matches = sum(x == 0 for x in costs)
    if n == 0:
        kind, decision, reason = 'unavailable', None, 'No candidate pronunciations'
    elif matches == n:
        kind, decision, reason = 'observed', 'pass', None
    elif matches == 0:
        kind, decision, reason = 'observed', 'fail', None
    else:
        kind, decision, reason = 'uncertain', None, 'Candidate pronunciations disagree'
    return {
        'kind': kind,
        'value': decision,
        'reason': reason,
        'candidateCount': n,
        'matchingCount': matches,
    }
