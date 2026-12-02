"""N-gram statistics over explicitly supplied string units."""


def ngram_statistics(units: list[str], n: int) -> dict:
    """Calculate distinct-n and repeat rate for overlapping n-grams."""
    if not isinstance(units, list) or any(not isinstance(unit, str) for unit in units):
        raise TypeError('Expected a list of strings')
    if type(n) is not int or n <= 0 or n > 9007199254740991:
        raise ValueError('n must be a positive safe integer')
    total = max(0, len(units) - n + 1)
    unique = len({tuple(units[i : i + n]) for i in range(total)})
    return {
        'n': n,
        'unit': 'caller-supplied string',
        'total': total,
        'unique': unique,
        'kind': 'observed' if total else 'unavailable',
        'reason': None if total else 'No n-grams available',
        'distinctN': unique / total if total else None,
        'repeatRate': 1 - unique / total if total else None,
    }


def ngram_novelty(generated: list[str], reference: list[str], n: int) -> dict:
    """Compare overlapping generated n-grams with an explicit reference."""
    if (
        not isinstance(generated, list)
        or not isinstance(reference, list)
        or any(not isinstance(unit, str) for unit in generated + reference)
    ):
        raise TypeError('Expected two lists of strings')
    if type(n) is not int or n <= 0 or n > 9007199254740991:
        raise ValueError('n must be a positive safe integer')
    total = max(0, len(generated) - n + 1)
    reference_total = max(0, len(reference) - n + 1)
    reason = (
        'No generated n-grams available'
        if not total
        else 'No reference n-grams available'
        if not reference_total
        else None
    )
    novel_count = None
    if reason is None:
        reference_ngrams = {tuple(reference[i : i + n]) for i in range(reference_total)}
        novel_count = sum(tuple(generated[i : i + n]) not in reference_ngrams for i in range(total))
    return {
        'n': n,
        'unit': 'caller-supplied string',
        'kind': 'observed' if reason is None else 'unavailable',
        'reason': reason,
        'numerator': novel_count,
        'denominator': total,
        'referenceNgramCount': reference_total,
        'value': novel_count / total if novel_count is not None else None,
    }
