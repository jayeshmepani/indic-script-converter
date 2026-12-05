import json
from pathlib import Path

from lipimala.metrics import adjacent_cohesion
import pytest


def test_cohesion_fixtures():
    for case in json.loads((Path(__file__).parent / 'cohesion.json').read_text()):
        result = adjacent_cohesion(case['vectors'])
        assert result['kind'] == case['kind']
        assert result['reason'] == case['reason']
        assert result['denominator'] == case['denominator']
        for key in ('value', 'numerator'):
            if case[key] is None:
                assert result[key] is None
            else:
                assert result[key] == pytest.approx(case[key], rel=0, abs=1e-14)
    with pytest.raises(ValueError):
        adjacent_cohesion([[1], [1, 2]])
    with pytest.raises(TypeError):
        adjacent_cohesion([None])
