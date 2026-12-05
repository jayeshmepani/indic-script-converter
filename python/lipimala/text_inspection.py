"""Inspection of the original Unicode scalar sequence."""

import json

from ._grapheme_data import DATA

_GRAPHEME_PROPERTIES = None


def _property(value: int, ranges: list) -> str | None:
    low, high = 0, len(ranges)
    while low < high:
        middle = (low + high) // 2
        if ranges[middle][0] <= value:
            low = middle + 1
        else:
            high = middle
    if low and value <= ranges[low - 1][1]:
        return ranges[low - 1][2]
    return None


def _grapheme_boundaries(scalars: list[int]) -> list[int]:
    global _GRAPHEME_PROPERTIES
    if not scalars:
        return [0]
    if _GRAPHEME_PROPERTIES is None:
        _GRAPHEME_PROPERTIES = json.loads(DATA)
    props = [_property(value, _GRAPHEME_PROPERTIES['gcb']) or 'Other' for value in scalars]
    indic = [_property(value, _GRAPHEME_PROPERTIES['incb']) for value in scalars]
    pict = [bool(_property(value, _GRAPHEME_PROPERTIES['ep'])) for value in scalars]
    boundaries = [0]
    regional_run = 1 if props[0] == 'Regional_Indicator' else 0
    for i in range(1, len(scalars)):
        left, right = props[i - 1], props[i]
        join = False
        if left == 'CR' and right == 'LF':
            join = True
        elif left in ('Control', 'CR', 'LF') or right in ('Control', 'CR', 'LF'):
            join = False
        elif (
            (left == 'L' and right in ('L', 'V', 'LV', 'LVT'))
            or (left in ('LV', 'V') and right in ('V', 'T'))
            or (left in ('LVT', 'T') and right == 'T')
            or right in ('Extend', 'ZWJ', 'SpacingMark')
            or left == 'Prepend'
        ):
            join = True
        elif indic[i] == 'Consonant':
            j = i - 1
            while j >= 0 and indic[j] == 'Extend':
                j -= 1
            join = j >= 0 and indic[j] == 'Linker'
        if not join and pict[i] and left == 'ZWJ':
            j = i - 2
            while j >= 0 and props[j] == 'Extend':
                j -= 1
            join = j >= 0 and pict[j]
        if not join and left == 'Regional_Indicator' and right == 'Regional_Indicator':
            join = regional_run % 2 == 1
        if not join:
            boundaries.append(i)
        regional_run = regional_run + 1 if right == 'Regional_Indicator' else 0
    boundaries.append(len(scalars))
    return boundaries


def inspect_unicode_scalars(text: str) -> dict:
    """Return the original text, its scalar count, and scalar values."""
    if not isinstance(text, str):
        raise TypeError('Expected a string')
    scalars = [ord(character) for character in text]
    if any(0xD800 <= value <= 0xDFFF for value in scalars):
        return {
            'original': text,
            'scalarStatus': 'unavailable',
            'scalarCount': None,
            'scalars': None,
        }
    return {
        'original': text,
        'scalarStatus': 'observed',
        'scalarCount': len(scalars),
        'scalars': scalars,
    }


inspectUnicodeScalars = inspect_unicode_scalars


def inspect_scalar_frequencies(text: str) -> dict:
    """Count original Unicode scalar values in order of first appearance."""
    scalars = inspect_unicode_scalars(text)['scalars']
    if scalars is None:
        return {'original': text, 'status': 'unavailable', 'scalarCount': None, 'frequencies': None}
    counts = {}
    for scalar in scalars:
        counts[scalar] = counts.get(scalar, 0) + 1
    return {
        'original': text,
        'status': 'observed',
        'scalarCount': len(scalars),
        'frequencies': [{'scalar': scalar, 'count': count} for scalar, count in counts.items()],
    }


inspectScalarFrequencies = inspect_scalar_frequencies


def inspect_lf_lines(text: str) -> dict:
    """Count fields separated by U+000A; preserve the final empty field."""
    scalars = inspect_unicode_scalars(text)['scalars']
    if scalars is None:
        return {
            'original': text,
            'status': 'unavailable',
            'lineCount': None,
            'lfCount': None,
            'separator': 'U+000A',
        }
    count = scalars.count(10)
    return {
        'original': text,
        'status': 'observed',
        'lineCount': count + 1,
        'lfCount': count,
        'separator': 'U+000A',
    }


inspectLfLines = inspect_lf_lines


def inspect_graphemes(text: str) -> dict:
    """Inspect Unicode 18.0 extended grapheme clusters of the original text."""
    scalar_result = inspect_unicode_scalars(text)
    scalars = scalar_result['scalars']
    if scalars is None:
        return {
            'original': text,
            'status': 'unavailable',
            'count': None,
            'boundaries': None,
            'clusters': None,
        }
    boundaries = _grapheme_boundaries(scalars)
    clusters = [text[boundaries[i] : boundaries[i + 1]] for i in range(len(boundaries) - 1)]
    return {
        'original': text,
        'status': 'observed',
        'count': len(clusters),
        'boundaries': boundaries,
        'clusters': clusters,
    }


inspectGraphemes = inspect_graphemes


def inspect_grapheme_frequencies(text: str) -> dict:
    """Count original extended grapheme clusters in first-appearance order."""
    clusters = inspect_graphemes(text)['clusters']
    if clusters is None:
        return {
            'original': text,
            'status': 'unavailable',
            'graphemeCount': None,
            'frequencies': None,
        }
    counts = {}
    for cluster in clusters:
        counts[cluster] = counts.get(cluster, 0) + 1
    return {
        'original': text,
        'status': 'observed',
        'graphemeCount': len(clusters),
        'frequencies': [{'grapheme': cluster, 'count': count} for cluster, count in counts.items()],
    }


inspectGraphemeFrequencies = inspect_grapheme_frequencies


def _deterministic_log2(probability: float) -> float:
    """Use fixed-order binary64 arithmetic for probabilities in (0, 1]."""
    x = probability
    exponent = 0
    while x < 1:
        x *= 2
        exponent -= 1
    y = (x - 1) / (x + 1)
    square = y * y
    term, series = y, 0.0
    for i in range(32):
        series += term / (2 * i + 1)
        term *= square
    return exponent + (2 * series) * 1.4426950408889634


def inspect_token_statistics(tokens: list[str]) -> dict:
    """Measure type-token ratio and unigram entropy over supplied tokens."""
    if not isinstance(tokens, list) or any(not isinstance(token, str) for token in tokens):
        raise TypeError('Expected a list of strings')
    original = tokens.copy()
    frequencies = {}
    for token in original:
        frequencies[token] = frequencies.get(token, 0) + 1
    token_count, type_count = len(original), len(frequencies)
    if token_count == 0:
        return {
            'original': original,
            'tokenCount': 0,
            'typeCount': 0,
            'status': 'unavailable',
            'typeTokenRatio': None,
            'entropyBits': None,
            'hapaxCount': 0,
            'dislegomenaCount': 0,
            'hapaxTypeRatio': None,
            'hapaxTokenRatio': None,
            'dislegomenaTypeRatio': None,
            'yuleK': None,
            'simpsonConcentration': None,
            'simpsonDiversity': None,
        }
    entropy = 0.0
    hapax_count = 0
    dislegomena_count = 0
    frequency_squares = 0
    for frequency in frequencies.values():
        probability = frequency / token_count
        entropy -= probability * _deterministic_log2(probability)
        hapax_count += frequency == 1
        dislegomena_count += frequency == 2
        frequency_squares += frequency * frequency
    concentration = (
        (frequency_squares - token_count) / (token_count * (token_count - 1))
        if token_count > 1
        else None
    )
    return {
        'original': original,
        'tokenCount': token_count,
        'typeCount': type_count,
        'status': 'observed',
        'typeTokenRatio': type_count / token_count,
        'entropyBits': entropy,
        'hapaxCount': hapax_count,
        'dislegomenaCount': dislegomena_count,
        'hapaxTypeRatio': hapax_count / type_count,
        'hapaxTokenRatio': hapax_count / token_count,
        'dislegomenaTypeRatio': dislegomena_count / type_count,
        'yuleK': 10000 * (frequency_squares - token_count) / (token_count * token_count),
        'simpsonConcentration': concentration,
        'simpsonDiversity': None if concentration is None else 1 - concentration,
    }


inspectTokenStatistics = inspect_token_statistics


def inspect_moving_average_ttr(tokens: list[str], window_size: int) -> dict:
    """Calculate moving-average TTR for the selected token window."""
    if not isinstance(tokens, list) or any(not isinstance(token, str) for token in tokens):
        raise TypeError('Expected a list of strings')
    if type(window_size) is not int or window_size <= 0 or window_size > 9007199254740991:
        raise ValueError('Window size must be a positive safe integer')
    original = tokens.copy()
    if len(original) < window_size:
        return {
            'original': original,
            'windowSize': window_size,
            'windowCount': 0,
            'status': 'unavailable',
            'movingAverageTtr': None,
        }
    counts = {}
    for token in original[:window_size]:
        counts[token] = counts.get(token, 0) + 1
    total = len(counts) / window_size
    window_count = len(original) - window_size + 1
    for i in range(window_size, len(original)):
        outgoing = original[i - window_size]
        counts[outgoing] -= 1
        if counts[outgoing] == 0:
            del counts[outgoing]
        incoming = original[i]
        counts[incoming] = counts.get(incoming, 0) + 1
        total += len(counts) / window_size
    return {
        'original': original,
        'windowSize': window_size,
        'windowCount': window_count,
        'status': 'observed',
        'movingAverageTtr': total / window_count,
    }


inspectMovingAverageTtr = inspect_moving_average_ttr

__all__ = [
    'inspectGraphemeFrequencies',
    'inspectGraphemes',
    'inspectLfLines',
    'inspectMovingAverageTtr',
    'inspectScalarFrequencies',
    'inspectTokenStatistics',
    'inspectUnicodeScalars',
    'inspect_grapheme_frequencies',
    'inspect_graphemes',
    'inspect_lf_lines',
    'inspect_moving_average_ttr',
    'inspect_scalar_frequencies',
    'inspect_token_statistics',
    'inspect_unicode_scalars',
    'projectScalarSpan',
    'project_scalar_span',
    'validateScalarSpanPartition',
    'validate_scalar_span_partition',
]


def validate_scalar_span_partition(source: str, target: str, spans: list[list[int]]) -> dict:
    """Validate a caller-supplied visible monotonic partition in scalar coordinates.

    Each span is [source start, source end, target start, target end]. A span
    may be empty on either side, but not both. This validates structural
    coverage only; it does not infer correspondence or recover a conversion.
    """
    if not isinstance(spans, list):
        raise TypeError('Expected a list of four-offset spans')
    for span in spans:
        if not isinstance(span, list) or len(span) != 4:
            raise ValueError('Each span must contain four offsets')
        if any(type(x) is not int or x < 0 or x > 9007199254740991 for x in span):
            raise ValueError('Offsets must be nonnegative safe integers')
    s = inspect_unicode_scalars(source)['scalarCount']
    t = inspect_unicode_scalars(target)['scalarCount']
    base = {
        'source': source,
        'target': target,
        'sourceScalarCount': s,
        'targetScalarCount': t,
        'spanCount': len(spans),
        'coordinateUnit': 'Unicode scalar',
        'interval': 'half-open',
    }
    if s is None or t is None:
        return {
            **base,
            'kind': 'unavailable',
            'valid': None,
            'issue': {'code': 'invalid-scalar-input', 'index': None},
        }
    source_pos = target_pos = 0
    issue = None
    for i, (ss, se, ts, te) in enumerate(spans):
        code = (
            'noncontiguous'
            if ss != source_pos or ts != target_pos
            else 'reversed'
            if se < ss or te < ts
            else 'out-of-bounds'
            if se > s or te > t
            else 'empty-span'
            if ss == se and ts == te
            else None
        )
        if code is not None:
            issue = {'code': code, 'index': i}
            break
        source_pos, target_pos = se, te
    if issue is None and (source_pos != s or target_pos != t):
        issue = {'code': 'incomplete', 'index': None}
    return {**base, 'kind': 'observed', 'valid': issue is None, 'issue': issue}


validateScalarSpanPartition = validate_scalar_span_partition


def project_scalar_span(
    source: str,
    target: str,
    spans: list[list[int]],
    start: int,
    end: int,
    direction: str = 'forward',
) -> dict:
    """Project a nonempty scalar interval conservatively through supplied groups."""
    if direction not in ('forward', 'reverse'):
        raise ValueError('Unknown projection direction')
    if (
        type(start) is not int
        or type(end) is not int
        or start < 0
        or end <= start
        or end > 9007199254740991
    ):
        raise ValueError('Expected a nonempty nonnegative safe-integer interval')
    partition = validate_scalar_span_partition(source, target, spans)
    base = {
        'direction': direction,
        'inputInterval': [start, end],
        'coordinateUnit': 'Unicode scalar',
        'interval': 'half-open',
        'boundaryPolicy': 'exclude boundary insertions',
    }
    if partition['kind'] != 'observed' or not partition['valid']:
        return {
            **base,
            'kind': 'unavailable',
            'reason': 'Partition is unavailable or invalid',
            'issue': partition['issue'],
            'outputInterval': None,
            'spanIndices': None,
        }
    input_count = (
        partition['sourceScalarCount'] if direction == 'forward' else partition['targetScalarCount']
    )
    if end > input_count:
        raise ValueError('Interval exceeds input scalar count')
    groups = spans if direction == 'forward' else [[ts, te, ss, se] for ss, se, ts, te in spans]
    selected = [i for i, (a, b, _, _) in enumerate(groups) if a < end and b > start and a < b]
    first, last = selected[0], selected[-1]
    partial = start > groups[first][0] or end < groups[last][1]
    return {
        **base,
        'kind': 'uncertain' if partial else 'observed',
        'reason': 'Input interval cuts through a supplied span' if partial else None,
        'issue': None,
        'outputInterval': [groups[first][2], groups[last][3]],
        'spanIndices': list(range(first, last + 1)),
    }


projectScalarSpan = project_scalar_span
