import json
from pathlib import Path

from lipimala import bland_altman
import pytest


def test_bland_altman_shared_vectors():
    for case in json.loads(Path(__file__).with_name('bland-altman.json').read_text()):
        result = bland_altman(case['x'], case['y'])
        assert result['excludedItems'] == case['excluded']
        assert result['points'] == case['points']
        if case['value'] is None:
            assert result['value'] is None
            assert result['kind'] == 'unavailable'
        else:
            assert result['kind'] == 'observed'
            assert result['value'] == pytest.approx(case['value'], rel=1e-14, abs=1e-14)


def test_bland_altman_invalid():
    for x, y in (([1], []), ([None], [True]), ([float('inf')], [1])):
        with pytest.raises((TypeError, ValueError)):
            bland_altman(x, y)
