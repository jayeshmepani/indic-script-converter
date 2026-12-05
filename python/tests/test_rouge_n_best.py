import json
from pathlib import Path

from lipimala import rouge_n_best_reference
import pytest


def test_rouge_n_best_shared_vectors():
    cases = json.loads(Path(__file__).with_name('rouge-n-best.json').read_text(encoding='utf8'))
    for case in cases:
        assert (
            rouge_n_best_reference(case['candidate'], case['references'], case['n'])
            == case['result']
        )
    with pytest.raises(ValueError):
        rouge_n_best_reference([], [], 0)
    with pytest.raises(TypeError):
        rouge_n_best_reference([], [None], 1)
