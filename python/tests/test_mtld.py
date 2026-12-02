import json
from pathlib import Path

from lipimala.metrics import mtld
import pytest


def test_mtld_fixtures():
    for case in json.loads((Path(__file__).parent / 'mtld.json').read_text()):
        result = mtld(case['tokens'])
        assert result['kind'] == case['kind']
        assert result['forwardCompleteFactors'] == case['fc']
        assert result['reverseCompleteFactors'] == case['rc']
        for actual, expected in [
            ('forwardPartialFactor', 'fp'),
            ('reversePartialFactor', 'rp'),
            ('forwardValue', 'fv'),
            ('reverseValue', 'rv'),
            ('value', 'value'),
        ]:
            if case[expected] is None:
                assert result[actual] is None
            else:
                assert result[actual] == pytest.approx(case[expected], rel=0, abs=1e-12)
    with pytest.raises(TypeError):
        mtld(['a', 2])
