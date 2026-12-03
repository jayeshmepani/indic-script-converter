import json
from pathlib import Path

from lipimala import kendall_exact_decimals, spearman_exact_decimals
import pytest


def test_decimal_ranks_shared_vectors():
    for case in json.loads(Path(__file__).with_name('exact-decimal-ranks.json').read_text()):
        for fn, key in ((spearman_exact_decimals, 'spearman'), (kendall_exact_decimals, 'kendall')):
            actual = fn(case['x'], case['y'])['value']
            assert actual == pytest.approx(case[key]) if case[key] is not None else actual is None


def test_decimal_ranks_invalid():
    for value in ('01', '+1', '.1', '1.', '1e2', '1\n', '', 1):
        with pytest.raises(ValueError):
            spearman_exact_decimals([value], ['1'])
