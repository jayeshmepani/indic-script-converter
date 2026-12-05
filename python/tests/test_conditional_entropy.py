import json
from pathlib import Path

from lipimala import conditional_entropy
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('conditional-entropy.json').read_text()):
        r = conditional_entropy(c['counts'])
        assert r['rowTotals'] == c['rows']
        assert (
            r['value'] == pytest.approx(c['value'], abs=1e-12)
            if c['value'] is not None
            else r['value'] is None
        )
    for v in ([[1], [1, 2]], [[-1]], [[True]], [[9007199254740991, 1]]):
        with pytest.raises(ValueError):
            conditional_entropy(v)


def test_small_tables_against_entropy_chain_rule():
    from itertools import product
    from math import log2

    def entropy(frequencies):
        total = sum(frequencies)
        return -sum((n / total) * log2(n / total) for n in frequencies if n)

    for flat in product(range(4), repeat=4):
        if not sum(flat):
            continue
        counts = [list(flat[:2]), list(flat[2:])]
        expected = entropy(flat) - entropy([sum(row) for row in counts])
        assert conditional_entropy(counts)['value'] == pytest.approx(expected, abs=1e-12)
