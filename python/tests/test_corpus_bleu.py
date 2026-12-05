import json
from pathlib import Path

from lipimala import corpus_bleu
import pytest


def test_shared_corpus_bleu():
    cases = json.loads(Path(__file__).with_name('corpus-bleu.json').read_text())
    for case in cases:
        result = corpus_bleu(case['candidates'], case['references'], case['maxOrder'])
        for key in ('kind', 'candidateLength', 'referenceLength'):
            assert result[key] == case[key], case['name']
        for key in ('value', 'brevityPenalty'):
            assert (
                result[key] == pytest.approx(case[key])
                if case[key] is not None
                else result[key] is None
            )
        for key, field in (('numerators', 'numerator'), ('denominators', 'denominator')):
            assert (
                [row[field] for row in result['orders']] if result['orders'] is not None else None
            ) == case[key]
    with pytest.raises(ValueError):
        corpus_bleu([['a']], [[]], 1)
    with pytest.raises(ValueError):
        corpus_bleu([], [], 0)
