import json
import math
from pathlib import Path

from lipimala import (
    inspect_graphemes,
    inspect_moving_average_ttr,
    inspect_token_statistics,
    inspect_unicode_scalars,
)
import pytest


def test_inspects_original_unicode_scalars():
    assert inspect_unicode_scalars('कि𑬀') == {
        'original': 'कि𑬀',
        'scalarStatus': 'observed',
        'scalarCount': 3,
        'scalars': [0x915, 0x93F, 0x11B00],
    }
    assert inspect_unicode_scalars('') == {
        'original': '',
        'scalarStatus': 'observed',
        'scalarCount': 0,
        'scalars': [],
    }
    assert inspect_unicode_scalars('a\u0304॑\U000e0001')['scalars'] == [0x61, 0x304, 0x951, 0xE0001]
    for text in ('\ud800', '\udfff'):
        assert inspect_unicode_scalars(text) == {
            'original': text,
            'scalarStatus': 'unavailable',
            'scalarCount': None,
            'scalars': None,
        }
        assert inspect_graphemes(text) == {
            'original': text,
            'status': 'unavailable',
            'count': None,
            'boundaries': None,
            'clusters': None,
        }


def test_unicode_18_grapheme_conformance():
    cases = json.loads(
        Path(__file__).with_name('grapheme-break-test.txt').read_text(encoding='utf8')
    )
    for scalars, expected in cases:
        text = ''.join(map(chr, scalars))
        result = inspect_graphemes(text)
        assert result['boundaries'] == expected
        assert ''.join(result['clusters']) == text
    assert len(cases) == 853
    assert inspect_graphemes('🇮' * 2049)['count'] == 1025


def test_token_statistics():
    tokens = ['राम', 'राम', 'कृष्ण', 'શિવ']
    assert inspect_token_statistics(tokens) == {
        'original': tokens,
        'tokenCount': 4,
        'typeCount': 3,
        'status': 'observed',
        'typeTokenRatio': 0.75,
        'entropyBits': 1.5,
        'hapaxCount': 2,
        'dislegomenaCount': 1,
        'hapaxTypeRatio': 2 / 3,
        'hapaxTokenRatio': 0.5,
        'dislegomenaTypeRatio': 1 / 3,
        'yuleK': 1250.0,
        'simpsonConcentration': 1 / 6,
        'simpsonDiversity': 1 - 1 / 6,
    }
    assert inspect_token_statistics([]) == {
        'original': [],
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
    with pytest.raises(TypeError):
        inspect_token_statistics([1])
    assert inspect_token_statistics(['a'])['simpsonConcentration'] is None
    assert (
        inspect_token_statistics(['a', 'b', 'b', 'c', 'c', 'c', 'c'])['entropyBits']
        == 1.3787834934861753
    )


def test_entropy_cross_runtime_and_math():
    cases = json.loads(Path(__file__).with_name('entropy-parity.txt').read_text(encoding='utf8'))
    for a, b, expected in cases:
        result = inspect_token_statistics(['a'] * a + ['b'] * b)['entropyBits']
        reference = -sum((n / (a + b)) * math.log2(n / (a + b)) for n in (a, b))
        assert result == expected
        assert abs(result - reference) < 3e-15
    assert len(cases) == 144


def test_moving_average_ttr():
    tokens = ['rain', 'rain', 'falls', 'softly']
    assert inspect_moving_average_ttr(tokens, 2) == {
        'original': tokens,
        'windowSize': 2,
        'windowCount': 3,
        'status': 'observed',
        'movingAverageTtr': 5 / 6,
    }
    assert inspect_moving_average_ttr(tokens, 1)['movingAverageTtr'] == 1
    assert inspect_moving_average_ttr(tokens, 4)['movingAverageTtr'] == 0.75
    assert inspect_moving_average_ttr(tokens, 5)['status'] == 'unavailable'
    with pytest.raises(ValueError):
        inspect_moving_average_ttr(tokens, 0)
