import json
from pathlib import Path

from lipimala.metrics import comparator_novelty
import pytest


def test_comparator_fixtures():
    for case in json.loads((Path(__file__).parent / 'comparator.json').read_text()):
        result = comparator_novelty(case['target'], case['comparators'])
        assert result['kind'] == case['kind']
        assert result['reason'] == case['reason']
        assert result['comparatorCount'] == len(case['comparators'])
        for actual, expected in [
            ('maximumSimilarity', 'maximum'),
            ('rawDistance', 'raw'),
            ('boundedNovelty', 'bounded'),
        ]:
            if case[expected] is None:
                assert result[actual] is None
            else:
                assert result[actual] == pytest.approx(case[expected], rel=0, abs=1e-14)
    with pytest.raises(ValueError):
        comparator_novelty([1], [[1, 2]])
    with pytest.raises(TypeError):
        comparator_novelty([1], [None])
