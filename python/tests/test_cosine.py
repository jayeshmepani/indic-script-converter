import json
from pathlib import Path

from lipimala.metrics import cosine_similarity
import pytest


def test_cosine_fixtures():
    for case in json.loads((Path(__file__).parent / 'cosine.json').read_text()):
        result = cosine_similarity(case['left'], case['right'])
        expected = case['value']
        assert result['dimension'] == len(case['left'])
        if expected is None:
            assert result['kind'] == 'unavailable'
            assert result['value'] is None
        else:
            assert result['kind'] == 'observed'
            assert result['value'] == pytest.approx(expected, rel=0, abs=1e-14)
    with pytest.raises(ValueError):
        cosine_similarity([1], [])
    with pytest.raises(ValueError):
        cosine_similarity([float('inf')], [1])
    with pytest.raises(TypeError):
        cosine_similarity([True], [1])
