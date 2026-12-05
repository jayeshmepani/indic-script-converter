import json
from pathlib import Path

from lipimala import self_bleu
import pytest


def test_self_bleu_shared_vectors():
    cases = json.loads(Path(__file__).with_name('self-bleu.json').read_text(encoding='utf8'))
    for case in cases:
        result = self_bleu(case['segments'], case['maxOrder'])
        assert result['kind'] == case['kind'], case['name']
        assert result['evaluatedCount'] == case['evaluatedCount']
        if case['value'] is None:
            assert result['value'] is None
        else:
            assert result['value'] == pytest.approx(case['value'], abs=1e-14)
        for actual, expected in zip(result['scores'], case['individual'], strict=True):
            assert (
                actual['value'] == pytest.approx(expected, abs=1e-14)
                if expected is not None
                else actual['value'] is None
            )
    with pytest.raises(ValueError):
        self_bleu([], 0)
    with pytest.raises(TypeError):
        self_bleu([[1]], 1)
