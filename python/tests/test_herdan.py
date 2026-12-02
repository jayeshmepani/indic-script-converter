import json
from pathlib import Path

from lipimala.metrics import herdan_c
import pytest


def test_herdan_fixtures():
    for case in json.loads((Path(__file__).parent / 'herdan.json').read_text()):
        result = herdan_c(case['tokens'])
        assert result['tokenCount'] == case['n']
        assert result['typeCount'] == case['v']
        assert result['kind'] == ('unavailable' if case['expected'] is None else 'observed')
        if case['expected'] is None:
            assert result['value'] is None
        else:
            assert result['value'] == pytest.approx(case['expected'], rel=0, abs=1e-14)
    with pytest.raises(TypeError):
        herdan_c(['a', 2])
