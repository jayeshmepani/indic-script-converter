import json
from pathlib import Path

from lipimala import rouge_n
import pytest


def test_rouge_n_shared_vectors():
    cases = json.loads(Path(__file__).with_name('rouge-n.json').read_text(encoding='utf8'))
    for case in cases:
        assert rouge_n(case['candidate'], case['reference'], case['n']) == case['result']
    for n in (0, -1, True, 9007199254740992):
        with pytest.raises(ValueError):
            rouge_n([], [], n)
    with pytest.raises(TypeError):
        rouge_n([1], [], 1)
