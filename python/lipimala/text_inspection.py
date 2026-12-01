"""Inspection of the original Unicode scalar sequence."""

import json

from ._grapheme_data import DATA

_GRAPHEME_PROPERTIES = json.loads(DATA)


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
    if not scalars:
        return [0]
    props = [_property(value, _GRAPHEME_PROPERTIES['gcb']) or 'Other' for value in scalars]
    indic = [_property(value, _GRAPHEME_PROPERTIES['incb']) for value in scalars]
    pict = [bool(_property(value, _GRAPHEME_PROPERTIES['ep'])) for value in scalars]
    boundaries = [0]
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
            j = i - 1
            while j >= 0 and props[j] == 'Regional_Indicator':
                j -= 1
            join = (i - 1 - j) % 2 == 1
        if not join:
            boundaries.append(i)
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

__all__ = [
    'inspectGraphemes',
    'inspectUnicodeScalars',
    'inspect_graphemes',
    'inspect_unicode_scalars',
]
