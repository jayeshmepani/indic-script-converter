import json
from pathlib import Path

from lipimala import spearman_rho
import pytest


def test_spearman_shared_vectors():
    cases = json.loads(Path(__file__).with_name('spearman-rho.json').read_text())
    for case in cases:
        result = spearman_rho(case['x'], case['y'])
        assert result['ranksX'] == case['ranksX']
        assert result['ranksY'] == case['ranksY']
        assert result['excludedItems'] == case['excluded']
        assert result['value'] is None or -1 <= result['value'] <= 1
        assert (
            result['value'] == pytest.approx(case['value'], abs=1e-14)
            if case['value'] is not None
            else result['value'] is None
        )


def test_spearman_invalid_values():
    for x, y in (([1], []), ([None], [True]), ([float('inf')], [1])):
        with pytest.raises((TypeError, ValueError)):
            spearman_rho(x, y)
