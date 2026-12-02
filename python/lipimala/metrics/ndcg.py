"""NDCG@k for a completely supplied, graded reference pool."""

from math import log2


def ndcg_at_k(judgments: list[int | None], k: int) -> dict:
    """Score a ranked complete pool using gains 2**grade - 1."""
    if not isinstance(judgments, list) or any(
        x is not None and (type(x) is not int or not 0 <= x <= 52) for x in judgments
    ):
        raise TypeError('Expected integer grades from 0 to 52 or null')
    if type(k) is not int or not 0 < k <= 9007199254740991:
        raise ValueError('k must be a positive safe integer')
    reason = (
        'Fewer than k ranked items'
        if len(judgments) < k
        else 'Missing relevance judgments in reference pool'
        if any(x is None for x in judgments)
        else None
    )
    dcg = ideal = None
    if reason is None:

        def score(values):
            return sum((2**grade - 1) / log2(rank + 2) for rank, grade in enumerate(values[:k]))

        dcg = score(judgments)
        ideal = score(sorted(judgments, reverse=True))
        if ideal == 0:
            reason = 'Ideal discounted gain is zero'
    return {
        'kind': 'observed' if reason is None else 'unavailable',
        'value': dcg / ideal if reason is None else None,
        'reason': reason,
        'dcg': dcg,
        'idealDcg': ideal,
        'k': k,
        'poolSize': len(judgments),
        'judgedCount': sum(x is not None for x in judgments),
        'gain': '2^grade-1',
        'discount': 'log2(rank+1)',
        'unit': 'ranked item',
    }
