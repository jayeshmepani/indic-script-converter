import json
from pathlib import Path

from lipimala import jaccard_similarity
import pytest


def test_jaccard_shared_vectors():
    cases = json.loads(Path(__file__).with_name('jaccard.json').read_text(encoding='utf8'))
    for case in cases:
        result = jaccard_similarity(case['left'], case['right'])
        for key in ('kind', 'value', 'numerator', 'denominator'):
            assert result[key] == case[key]
        assert result['reason'] == ('The union is empty' if case['kind'] == 'unavailable' else None)
    with pytest.raises(TypeError):
        jaccard_similarity(['x', 1], [])
