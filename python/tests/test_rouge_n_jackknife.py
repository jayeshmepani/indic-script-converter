import json
from pathlib import Path

from lipimala import rouge_n_jackknife_recall
import pytest


def test_rouge_n_jackknife_shared_vectors():
    cases = json.loads(
        Path(__file__).with_name('rouge-n-jackknife.json').read_text(encoding='utf8')
    )
    for case in cases:
        assert (
            rouge_n_jackknife_recall(case['candidate'], case['references'], case['n'])
            == case['result']
        )
    with pytest.raises(ValueError):
        rouge_n_jackknife_recall([], [], 0)
    with pytest.raises(TypeError):
        rouge_n_jackknife_recall([], [None], 1)
