import json
from pathlib import Path

from lipimala import exact_pattern_match
import pytest


def test_exact_pattern_match_shared_vectors():
    cases = json.loads(
        Path(__file__).with_name('exact-pattern-match.json').read_text(encoding='utf8')
    )
    for case in cases:
        assert exact_pattern_match(case['reference'], case['predicted']) == case['result']
    with pytest.raises(ValueError):
        exact_pattern_match(['a'], [])
    with pytest.raises(TypeError):
        exact_pattern_match([1], ['1'])
