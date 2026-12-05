"""Set similarity for caller-supplied units, without implicit normalization."""


def jaccard_similarity(left: list[str], right: list[str]) -> dict:
    """Return Jaccard similarity and its intersection and union counts."""
    if (
        not isinstance(left, list)
        or not isinstance(right, list)
        or any(not isinstance(unit, str) for unit in left + right)
    ):
        raise TypeError('Expected two lists of strings')
    a, b = set(left), set(right)
    numerator, denominator = len(a & b), len(a | b)
    return {
        'kind': 'observed' if denominator else 'unavailable',
        'value': numerator / denominator if denominator else None,
        'reason': None if denominator else 'The union is empty',
        'numerator': numerator,
        'denominator': denominator,
    }
