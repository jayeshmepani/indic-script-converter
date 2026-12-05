import json
from pathlib import Path

from lipimala import precision_at_k
import pytest


def test_precision_at_k_shared_vectors():
    cases = json.loads(Path(__file__).with_name('precision-at-k.json').read_text(encoding='utf8'))
    for case in cases:
        result = precision_at_k(case['judgments'], case['k'])
        for key in (
            'kind',
            'value',
            'reason',
            'numerator',
            'denominator',
            'retrievedCount',
            'judgedCount',
        ):
            assert result[key] == case[key]
        assert result['unit'] == 'ranked item'
    for k in (0, -1, True, 9007199254740992):
        with pytest.raises(ValueError):
            precision_at_k([True], k)
    with pytest.raises(TypeError):
        precision_at_k([1], 1)
