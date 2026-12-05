import json
from pathlib import Path

from lipimala import kendall_exact_integers, spearman_exact_integers
import pytest


def test_exact_ranks_shared_vectors():
    for case in json.loads(Path(__file__).with_name('exact-ranks.json').read_text()):
        for function, key in (
            (spearman_exact_integers, 'spearman'),
            (kendall_exact_integers, 'kendall'),
        ):
            actual = function(case['x'], case['y'])['value']
            assert actual == pytest.approx(case[key]) if case[key] is not None else actual is None


def test_exact_ranks_invalid_values():
    for invalid in ('01', '-0', '+1', '1\n', '', 1):
        with pytest.raises(ValueError):
            spearman_exact_integers([invalid], ['1'])
