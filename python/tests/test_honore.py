import json
from pathlib import Path

from lipimala.metrics import honore_r
import pytest


def test_honore_fixtures():
    for case in json.loads((Path(__file__).parent / 'honore.json').read_text()):
        result = honore_r(case['tokens'])
        assert result['tokenCount'] == case['n']
        assert result['typeCount'] == case['v']
        assert result['hapaxCount'] == case['v1']
        assert result['kind'] == ('unavailable' if case['expected'] is None else 'observed')
        if case['expected'] is None:
            assert result['value'] is None
        else:
            assert result['value'] == pytest.approx(case['expected'], rel=0, abs=1e-12)
    with pytest.raises(TypeError):
        honore_r(['a', 2])
