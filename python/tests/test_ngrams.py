import json
from pathlib import Path

from lipimala import ngram_statistics
import pytest


def test_ngram_shared_vectors():
    cases = json.loads(Path(__file__).with_name('ngrams.json').read_text(encoding='utf8'))
    for case in cases:
        result = ngram_statistics(case['units'], case['n'])
        for key in ('n', 'total', 'unique', 'kind', 'distinctN', 'repeatRate'):
            assert result[key] == case[key]
        assert result['reason'] == ('No n-grams available' if not case['total'] else None)
        assert result['unit'] == 'caller-supplied string'
    for n in (0, -1, True, 9007199254740992):
        with pytest.raises(ValueError):
            ngram_statistics(['a'], n)
    with pytest.raises(TypeError):
        ngram_statistics(['a', 1], 1)
