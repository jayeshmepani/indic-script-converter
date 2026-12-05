import json
from pathlib import Path

from lipimala import rouge_n_pooled_recall
import pytest


def test_rouge_n_pooled_shared_vectors():
    cases = json.loads(Path(__file__).with_name('rouge-n-pooled.json').read_text(encoding='utf8'))
    for case in cases:
        assert (
            rouge_n_pooled_recall(case['candidate'], case['references'], case['n'])
            == case['result']
        )
    with pytest.raises(ValueError):
        rouge_n_pooled_recall([], [], 0)
    with pytest.raises(TypeError):
        rouge_n_pooled_recall([], [None], 1)
