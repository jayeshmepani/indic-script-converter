import json
from pathlib import Path

from lipimala import ngram_novelty
import pytest


def test_ngram_novelty_shared_vectors():
    cases = json.loads(Path(__file__).with_name('ngram-novelty.json').read_text(encoding='utf8'))
    for case in cases:
        result = ngram_novelty(case['generated'], case['reference'], case['n'])
        for key in (
            'n',
            'kind',
            'numerator',
            'denominator',
            'referenceNgramCount',
            'value',
            'reason',
        ):
            assert result[key] == case[key]
        assert result['unit'] == 'caller-supplied string'
    for n in (0, -1, True, 9007199254740992):
        with pytest.raises(ValueError):
            ngram_novelty(['a'], ['a'], n)
    with pytest.raises(TypeError):
        ngram_novelty(['a'], [1], 1)
