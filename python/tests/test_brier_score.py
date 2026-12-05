import json
import math
from pathlib import Path

from lipimala import brier_score
import pytest


def test_brier_score_shared_vectors():
    cases = json.loads(Path(__file__).with_name('brier-score.json').read_text(encoding='utf8'))
    for case in cases:
        result = brier_score(case['expected'], case['probabilities'])
        for key in (
            'kind',
            'value',
            'reason',
            'numerator',
            'denominator',
            'totalItems',
            'excludedItems',
        ):
            assert result[key] == case[key]
        assert result['unit'] == 'item'
    for value in (-0.01, 1.01, math.nan, math.inf, True, 10**1000):
        with pytest.raises(ValueError):
            brier_score([True], [value])
    with pytest.raises(TypeError):
        brier_score([1], [0.5])
    with pytest.raises(ValueError):
        brier_score([True], [])
