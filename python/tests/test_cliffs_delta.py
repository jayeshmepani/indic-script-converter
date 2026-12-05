from itertools import product
import json
from pathlib import Path

from lipimala import cliffs_delta
import pytest


def test_shared_cases():
    cases = json.loads(Path(__file__).with_name('cliffs-delta.json').read_text(encoding='utf8'))
    for case in cases:
        result = cliffs_delta(case['first'], case['second'])
        for key, expected in case.items():
            if key not in ('first', 'second'):
                assert result[key] == expected
    for bad in ([True], [1.5], [9007199254740992]):
        with pytest.raises(ValueError):
            cliffs_delta(bad, [])


def test_pairwise_oracle():
    samples = [list(x) for n in range(1, 4) for x in product(range(-1, 2), repeat=n)]
    for first in samples:
        for second in samples:
            result = cliffs_delta(first, second)
            assert result['wins'] == sum(x > y for x in first for y in second)
            assert result['losses'] == sum(x < y for x in first for y in second)
            assert result['ties'] == sum(x == y for x in first for y in second)
