"""Weighted phone edit distance over caller-supplied sequences and costs."""

import math


def weighted_phone_edit_distance(
    source, target, insertion_cost, deletion_cost, substitutions, threshold
):
    """Compute minimum cost and deterministic traceback; absent substitutions are forbidden.

    Substitutions are [source phone, target phone, cost] triples. Matching phones
    always cost zero. A zero cost alone does not certify a linguistic license.
    """
    if not isinstance(source, list) or not isinstance(target, list):
        raise TypeError('Phone sequences must be lists')
    if any(not isinstance(v, str) or not v for v in source + target):
        raise ValueError('Phones must be nonempty strings')

    def valid_cost(v):
        try:
            return type(v) in (int, float) and math.isfinite(v) and 0 <= v <= 1.7976931348623157e308
        except OverflowError:
            return False

    if not all(valid_cost(v) for v in (insertion_cost, deletion_cost, threshold)):
        raise ValueError('Costs and threshold must be finite and nonnegative')
    if not isinstance(substitutions, list):
        raise TypeError('Substitutions must be a list')
    weights = {}
    for row in substitutions:
        if (
            not isinstance(row, list)
            or len(row) != 3
            or any(not isinstance(v, str) or not v for v in row[:2])
            or not valid_cost(row[2])
        ):
            raise ValueError('Invalid substitution triple')
        key = (row[0], row[1])
        if key in weights or row[0] == row[1]:
            raise ValueError('Duplicate or identical substitution pair')
        weights[key] = float(row[2])
    ins, delete, threshold = map(float, (insertion_cost, deletion_cost, threshold))
    n, m = len(source), len(target)
    dp = [[math.inf] * (m + 1) for _ in range(n + 1)]
    back = [[None] * (m + 1) for _ in range(n + 1)]
    dp[0][0] = 0.0
    for i in range(n + 1):
        for j in range(m + 1):
            if i == 0 and j == 0:
                continue
            choices = []
            if i and j:
                a, b = source[i - 1], target[j - 1]
                cost = 0.0 if a == b else weights.get((a, b))
                if cost is not None:
                    choices.append(
                        (
                            dp[i - 1][j - 1] + cost,
                            'match' if a == b else 'substitute',
                            i - 1,
                            j - 1,
                            cost,
                        )
                    )
            if i:
                choices.append((dp[i - 1][j] + delete, 'delete', i - 1, j, delete))
            if j:
                choices.append((dp[i][j - 1] + ins, 'insert', i, j - 1, ins))
            selected = min(choices, key=lambda v: v[0])
            dp[i][j], back[i][j] = selected[0], selected[1:]
    total = dp[n][m]
    result = {
        'kind': 'observed' if math.isfinite(total) else 'unavailable',
        'cost': None,
        'normalizedCost': None,
        'threshold': threshold,
        'withinThreshold': None,
        'zeroCost': None,
        'trace': None,
        'normalizationLength': max(n, m),
        'reason': None,
    }
    if not math.isfinite(total):
        result['reason'] = 'Edit cost exceeds the finite numeric range'
        return result
    trace = []
    i, j = n, m
    while i or j:
        op, prev_i, prev_j, cost = back[i][j]
        trace.append(
            {
                'operation': op,
                'sourceIndex': prev_i if op != 'insert' else None,
                'targetIndex': prev_j if op != 'delete' else None,
                'cost': cost,
            }
        )
        i, j = prev_i, prev_j
    trace.reverse()
    result.update(
        cost=total,
        normalizedCost=total / max(n, m) if n or m else None,
        withinThreshold=total <= threshold,
        zeroCost=total == 0,
        trace=trace,
    )
    return result


def compare_phone_candidates(
    candidates, templates, insertion_cost, deletion_cost, substitutions, threshold
):
    """Compare candidates to caller-licensed templates; retain each minimum traceback.

    Template legality, costs, and candidate completeness are caller assertions.
    Equal minima select the first template. Missing evidence is unavailable.
    """
    from ..validation.decision import candidate_decision

    if not isinstance(candidates, list) or not isinstance(templates, list):
        raise TypeError('Candidates and templates must be lists')
    # Validate configuration even for empty inputs.
    weighted_phone_edit_distance([], [], insertion_cost, deletion_cost, substitutions, threshold)
    for seq in candidates + templates:
        if not isinstance(seq, list) or any(not isinstance(p, str) or not p for p in seq):
            raise ValueError('Phone sequences must be lists of nonempty strings')
    if not candidates or not templates:
        return {
            'kind': 'unavailable',
            'reason': 'Candidates and licensed templates are required',
            'candidates': [],
            'decision': None,
        }
    results = []
    for candidate in candidates:
        best = None
        for index, template in enumerate(templates):
            result = weighted_phone_edit_distance(
                candidate, template, insertion_cost, deletion_cost, substitutions, threshold
            )
            if result['kind'] == 'observed' and (
                best is None or result['cost'] < best['result']['cost']
            ):
                best = {'templateIndex': index, 'result': result}
        if best is None:
            return {
                'kind': 'unavailable',
                'reason': 'No finite edit cost for a candidate',
                'candidates': results,
                'decision': None,
            }
        results.append(best)
    decision = candidate_decision([r['result']['cost'] for r in results])
    return {'kind': 'observed', 'reason': None, 'candidates': results, 'decision': decision}
