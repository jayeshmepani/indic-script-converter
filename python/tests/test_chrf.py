import json
from pathlib import Path

from lipimala import chrf
import pytest


def test_chrf_shared_vectors():
    cases = json.loads(Path(__file__).with_name('chrf.json').read_text(encoding='utf8'))
    for case in cases:
        result = chrf(case['candidate'], case['reference'], case['maxOrder'], case['beta'])
        assert result['kind'] == case['kind'], case['name']
        for key in ('value', 'meanPrecision', 'meanRecall'):
            if case[key] is None:
                assert result[key] is None
            else:
                assert result[key] == pytest.approx(case[key], abs=1e-14), case['name']
        assert (
            [x['overlap'] for x in result['orders']] if result['orders'] is not None else None
        ) == case['overlaps']
    for beta in (0, -1, True, float('inf'), float('nan')):
        with pytest.raises(ValueError):
            chrf([], [], 1, beta)
    with pytest.raises(ValueError):
        chrf([], [], 0)
    with pytest.raises(TypeError):
        chrf([1], [], 1)
