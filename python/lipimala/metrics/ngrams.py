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


def rouge_n(candidate: list[str], reference: list[str], n: int) -> dict:
    """Single-reference clipped n-gram recall over supplied units."""
    if (
        not isinstance(candidate, list)
        or not isinstance(reference, list)
        or any(not isinstance(x, str) for x in candidate + reference)
    ):
        raise TypeError('Expected two lists of strings')
    if type(n) is not int or n <= 0 or n > 9007199254740991:
        raise ValueError('n must be a positive safe integer')
    from collections import Counter

    candidate_count = max(0, len(candidate) - n + 1)
    reference_count = max(0, len(reference) - n + 1)
    c = Counter(tuple(candidate[i : i + n]) for i in range(candidate_count))
    ref = Counter(tuple(reference[i : i + n]) for i in range(reference_count))
    overlap = sum(min(count, c[gram]) for gram, count in ref.items())
    reason = None if reference_count else 'No reference n-grams available'
    return {
        'kind': 'observed' if reference_count else 'unavailable',
        'value': overlap / reference_count if reference_count else None,
        'reason': reason,
        'n': n,
        'unit': 'caller-supplied string',
        'numerator': overlap,
        'denominator': reference_count,
        'candidateNgramCount': candidate_count,
    }


def rouge_n_scores(candidate: list[str], reference: list[str], n: int) -> dict:
    """Single-reference clipped n-gram precision, recall and F1."""
    recall = rouge_n(candidate, reference, n)
    overlap = recall['numerator']
    candidate_count = recall['candidateNgramCount']
    reference_count = recall['denominator']

    def measure(numerator: int, denominator: int, reason: str) -> dict:
        return {
            'kind': 'observed' if denominator else 'unavailable',
            'value': numerator / denominator if denominator else None,
            'reason': None if denominator else reason,
            'numerator': numerator,
            'denominator': denominator,
        }

    precision = measure(overlap, candidate_count, 'No candidate n-grams available')
    f1_denominator = candidate_count + reference_count
    f1 = measure(2 * overlap, f1_denominator, 'No n-grams available')
    if not candidate_count or not reference_count:
        f1.update(kind='unavailable', value=None, reason='Precision or recall is unavailable')
    return {
        'n': n,
        'unit': 'caller-supplied string',
        'overlapCount': overlap,
        'candidateNgramCount': candidate_count,
        'referenceNgramCount': reference_count,
        'precision': precision,
        'recall': measure(overlap, reference_count, 'No reference n-grams available'),
        'f1': f1,
    }


def rouge_n_best_reference(candidate: list[str], references: list[list[str]], n: int) -> dict:
    """Best pairwise ROUGE-N recall; require every reference to be evaluable."""
    rouge_n(candidate, [], n)  # Validate even for an empty reference list.
    if not isinstance(references, list):
        raise TypeError('Expected a list of reference lists')
    scores = [rouge_n(candidate, reference, n) for reference in references]
    evaluated = sum(score['kind'] == 'observed' for score in scores)
    reason = (
        'No references supplied'
        if not scores
        else 'Reference n-grams unavailable'
        if evaluated < len(scores)
        else None
    )
    value = max(score['value'] for score in scores) if reason is None else None
    indices = (
        [i for i, score in enumerate(scores) if score['value'] == value] if reason is None else None
    )
    return {
        'kind': 'observed' if reason is None else 'unavailable',
        'value': value,
        'reason': reason,
        'n': n,
        'unit': 'caller-supplied string',
        'policy': 'maximum-pairwise-recall',
        'referenceCount': len(scores),
        'evaluatedReferenceCount': evaluated,
        'bestReferenceIndices': indices,
        'pairwise': scores,
    }


def rouge_n_pooled_recall(candidate: list[str], references: list[list[str]], n: int) -> dict:
    """Pooled-reference ROUGE-N recall over fully evaluable references."""
    base = rouge_n_best_reference(candidate, references, n)
    scores = base['pairwise']
    numerator = sum(score['numerator'] for score in scores)
    denominator = sum(score['denominator'] for score in scores)
    return {
        'kind': base['kind'],
        'value': numerator / denominator if base['kind'] == 'observed' else None,
        'reason': base['reason'],
        'n': n,
        'unit': 'caller-supplied string',
        'policy': 'pooled-reference-recall',
        'numerator': numerator,
        'denominator': denominator,
        'referenceCount': base['referenceCount'],
        'evaluatedReferenceCount': base['evaluatedReferenceCount'],
        'pairwise': scores,
    }


def rouge_n_jackknife_recall(candidate: list[str], references: list[list[str]], n: int) -> dict:
    """Mean of leave-one-reference-out best pairwise ROUGE-N recalls."""
    base = rouge_n_best_reference(candidate, references, n)
    scores = base['pairwise']
    reason = base['reason']
    if reason is None and len(scores) < 2:
        reason = 'At least two references required'
    leave_one_out = None
    value = None
    if reason is None:
        first = second = -1.0
        best_index = -1
        for i, score in enumerate(scores):
            x = score['value']
            if x >= first:
                second, first, best_index = first, x, i
            elif x > second:
                second = x
        leave_one_out = [second if i == best_index else first for i in range(len(scores))]
        total = 0.0
        for x in leave_one_out:
            total += x
        value = total / len(scores)
    return {
        'kind': 'observed' if reason is None else 'unavailable',
        'value': value,
        'reason': reason,
        'n': n,
        'unit': 'caller-supplied string',
        'policy': 'jackknife-mean-best-pairwise-recall',
        'referenceCount': base['referenceCount'],
        'evaluatedReferenceCount': base['evaluatedReferenceCount'],
        'leaveOneOutScores': leave_one_out,
        'pairwise': scores,
    }


def corpus_bleu(
    candidates: list[list[str]], references: list[list[list[str]]], max_order: int = 4
) -> dict:
    """Unsmoothed corpus BLEU with closest-length multiple references.

    Units and segmentation are supplied by the caller; no normalization is applied.
    """
    from collections import Counter
    import math

    if type(max_order) is not int or max_order <= 0 or max_order > 9007199254740991:
        raise ValueError('max_order must be a positive safe integer')
    if (
        not isinstance(candidates, list)
        or not isinstance(references, list)
        or len(candidates) != len(references)
    ):
        raise ValueError('Candidates and references must be equally sized lists')
    for candidate, refs in zip(candidates, references, strict=True):
        if not isinstance(candidate, list) or any(not isinstance(x, str) for x in candidate):
            raise TypeError('Expected candidate lists of strings')
        if not isinstance(refs, list) or not refs:
            raise ValueError('Each candidate requires at least one reference')
        if any(
            not isinstance(ref, list) or any(not isinstance(x, str) for x in ref) for ref in refs
        ):
            raise TypeError('Expected reference lists of strings')
    c = sum(map(len, candidates))
    r = sum(
        min((len(ref) for ref in refs), key=lambda x: (abs(x - len(candidate)), x))
        for candidate, refs in zip(candidates, references, strict=True)
    )
    # If the maximum order has no candidate n-grams, no score can be computed;
    # avoid allocating a potentially enormous caller-requested array.
    if not c or max_order > max((len(x) for x in candidates), default=0):
        return {
            'kind': 'unavailable',
            'value': None,
            'reason': 'No candidate n-grams for at least one order',
            'maxOrder': max_order,
            'candidateLength': c,
            'referenceLength': r,
            'orders': None,
            'brevityPenalty': None,
            'unit': 'caller-supplied string',
            'smoothing': 'none',
        }
    orders = []
    for n in range(1, max_order + 1):
        numerator = denominator = 0
        for candidate, refs in zip(candidates, references, strict=True):

            def counts(units, order):
                return Counter(
                    tuple(units[i : i + order]) for i in range(max(0, len(units) - order + 1))
                )

            cand = counts(candidate, n)
            maxima = Counter()
            for ref in refs:
                maxima |= counts(ref, n)
            numerator += sum(min(count, maxima[gram]) for gram, count in cand.items())
            denominator += max(0, len(candidate) - n + 1)
        orders.append(
            {
                'n': n,
                'numerator': numerator,
                'denominator': denominator,
                'precision': numerator / denominator,
            }
        )
    bp = math.exp(min(0.0, 1.0 - r / c))
    value = (
        0.0
        if any(x['numerator'] == 0 for x in orders)
        else bp * math.exp(sum(math.log(x['precision']) for x in orders) / max_order)
    )
    return {
        'kind': 'observed',
        'value': value,
        'reason': None,
        'maxOrder': max_order,
        'candidateLength': c,
        'referenceLength': r,
        'orders': orders,
        'brevityPenalty': bp,
        'unit': 'caller-supplied string',
        'smoothing': 'none',
    }


def chrf(candidate: list[str], reference: list[str], max_order: int = 6, beta: float = 2.0) -> dict:
    """Single-reference chrF over caller-supplied character units, without smoothing."""
    import math

    if type(max_order) is not int or max_order <= 0 or max_order > 9007199254740991:
        raise ValueError('max_order must be a positive safe integer')
    if isinstance(beta, bool) or not isinstance(beta, (int, float)):
        raise ValueError('beta must be a positive finite number')
    try:
        beta = float(beta)
    except OverflowError as exc:
        raise ValueError('beta must be a positive finite number') from exc
    if not math.isfinite(beta) or beta <= 0:
        raise ValueError('beta must be a positive finite number')
    rouge_n(candidate, reference, 1)  # Validate both supplied unit lists.
    base = {
        'maxOrder': max_order,
        'beta': beta,
        'unit': 'caller-supplied character unit',
        'whitespace': 'as supplied',
        'smoothing': 'none',
    }
    if max_order > min(len(candidate), len(reference)):
        return {
            **base,
            'kind': 'unavailable',
            'value': None,
            'reason': 'An n-gram order is unavailable',
            'orders': None,
            'meanPrecision': None,
            'meanRecall': None,
        }
    orders = []
    for n in range(1, max_order + 1):
        score = rouge_n(candidate, reference, n)
        overlap = score['numerator']
        ct = score['candidateNgramCount']
        rt = score['denominator']
        orders.append(
            {
                'n': n,
                'overlap': overlap,
                'candidateCount': ct,
                'referenceCount': rt,
                'precision': overlap / ct,
                'recall': overlap / rt,
            }
        )
    p = sum(item['precision'] for item in orders) / max_order
    r = sum(item['recall'] for item in orders) / max_order
    inv = 1 / beta if beta > 1 else beta
    square = inv * inv
    weight = 1 / (1 + square) if beta > 1 else square / (1 + square)
    value = p * r / (weight * p + (1 - weight) * r) if p and r else 0.0
    return {
        **base,
        'kind': 'observed',
        'value': value,
        'reason': None,
        'orders': orders,
        'meanPrecision': p,
        'meanRecall': r,
    }


def self_bleu(segments: list[list[str]], max_order: int = 4) -> dict:
    """Mean unsmoothed leave-one-out segment BLEU over supplied token sequences."""
    corpus_bleu([], [], max_order)
    if not isinstance(segments, list):
        raise TypeError('Expected a list of token lists')
    for segment in segments:
        if not isinstance(segment, list) or any(not isinstance(x, str) for x in segment):
            raise TypeError('Expected a list of token lists')
    base = {
        'maxOrder': max_order,
        'unit': 'caller-supplied string',
        'smoothing': 'none',
        'segmentCount': len(segments),
        'referencePolicy': 'leave-one-out',
    }
    if len(segments) < 2:
        return {
            **base,
            'kind': 'unavailable',
            'value': None,
            'reason': 'At least two segments required',
            'scores': [],
            'evaluatedCount': 0,
        }
    scores = [
        corpus_bleu([segment], [segments[:i] + segments[i + 1 :]], max_order)
        for i, segment in enumerate(segments)
    ]
    evaluated = sum(x['kind'] == 'observed' for x in scores)
    value = sum(x['value'] for x in scores) / len(scores) if evaluated == len(scores) else None
    return {
        **base,
        'kind': 'observed' if value is not None else 'unavailable',
        'value': value,
        'reason': None if value is not None else 'At least one segment score is unavailable',
        'scores': scores,
        'evaluatedCount': evaluated,
    }
