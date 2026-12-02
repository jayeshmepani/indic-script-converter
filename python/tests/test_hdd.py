import json
from pathlib import Path

from lipimala.metrics import hd_d
import pytest


def test_hdd_fixtures():
    for case in json.loads((Path(__file__).parent / 'hdd.json').read_text()):
        result = hd_d(case['tokens'], case['sampleSize'])
        assert result['tokenCount'] == case['n']
        assert result['typeCount'] == case['v']
        assert result['sampleSize'] == case['sampleSize']
        assert result['kind'] == ('unavailable' if case['value'] is None else 'observed')
        if case['value'] is None:
            assert result['value'] is None
            assert result['expectedTypes'] is None
        else:
            assert result['value'] == pytest.approx(case['value'], rel=0, abs=1e-14)
            assert result['expectedTypes'] == pytest.approx(case['expected'], rel=0, abs=1e-14)
    for value in [0, -1, 1.5, True, 9007199254740992]:
        with pytest.raises(ValueError):
            hd_d(['a'], value)
    with pytest.raises(TypeError):
        hd_d(['a', 2], 1)
