import json
from pathlib import Path

from lipimala import rouge_n_scores
import pytest


def test_rouge_n_scores_shared_vectors():
    cases = json.loads(Path(__file__).with_name('rouge-n-scores.json').read_text(encoding='utf8'))
    for case in cases:
        assert rouge_n_scores(case['candidate'], case['reference'], case['n']) == case['result']
    with pytest.raises(ValueError):
        rouge_n_scores([], [], 0)
    with pytest.raises(TypeError):
        rouge_n_scores([1], [], 1)
