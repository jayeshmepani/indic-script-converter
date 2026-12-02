import json
from pathlib import Path

from lipimala.metrics import ndcg_at_k
import pytest


def test_ndcg_fixtures():
    for case in json.loads((Path(__file__).parent / 'ndcg.json').read_text()):
        result = ndcg_at_k(case['judgments'], case['k'])
        assert result['kind'] == case['kind']
        assert result['reason'] == case['reason']
        for key in ('dcg', 'idealDcg', 'value'):
            if case[key] is None:
                assert result[key] is None
            else:
                assert result[key] == pytest.approx(case[key], rel=1e-14, abs=1e-14)
    for x in [-1, 53, 1.5, True]:
        with pytest.raises(TypeError):
            ndcg_at_k([x], 1)
    with pytest.raises(ValueError):
        ndcg_at_k([1], 0)
