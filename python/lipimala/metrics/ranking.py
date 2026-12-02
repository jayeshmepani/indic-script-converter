"""Ranking metrics over caller-supplied relevance judgments."""


def precision_at_k(judgments: list[bool | None], k: int) -> dict:
    """Compute precision over the first k ranked, fully judged items."""
    if not isinstance(judgments, list) or any(
        judgment is not None and type(judgment) is not bool for judgment in judgments
    ):
        raise TypeError('Expected a list of booleans or null judgments')
    if type(k) is not int or k <= 0 or k > 9007199254740991:
        raise ValueError('k must be a positive safe integer')
    top = judgments[:k]
    retrieved = len(top)
    judged = sum(judgment is not None for judgment in top)
    reason = (
        'Fewer than k ranked items'
        if retrieved < k
        else 'Missing relevance judgments in top k'
        if judged < k
        else None
    )
    numerator = sum(judgment is True for judgment in top) if reason is None else None
    return {
        'kind': 'observed' if reason is None else 'unavailable',
        'value': numerator / k if numerator is not None else None,
        'reason': reason,
        'numerator': numerator,
        'denominator': k,
        'retrievedCount': retrieved,
        'judgedCount': judged,
        'unit': 'ranked item',
    }
