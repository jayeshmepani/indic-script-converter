from itertools import product
import json
import math
from pathlib import Path

from lipimala import jensen_shannon_divergence
import pytest


def test_shared():
    for case in json.loads(Path(__file__).with_name('jensen-shannon.json').read_text()):
        result = jensen_shannon_divergence(case['p'], case['q'])
        assert result['pTotal'] == sum(case['p'])
        assert result['qTotal'] == sum(case['q'])
        if case['value'] is None:
            assert result['kind'] == 'unavailable'
            assert result['value'] is None
        else:
            assert result['kind'] == 'observed'
            assert result['value'] == pytest.approx(case['value'], abs=1e-12)
    for p, q in (([1], [1, 2]), ([-1], [1]), ([True], [1]), ([9007199254740991], [1])):
        with pytest.raises(ValueError):
            jensen_shannon_divergence(p, q)


def test_against_direct_kl_definition():
    vectors = [list(v) for v in product(range(4), repeat=2) if sum(v)]
    for p in vectors:
        for q in vectors:
            p_dist = [n / sum(p) for n in p]
            q_dist = [n / sum(q) for n in q]
            mixture = [(a + b) / 2 for a, b in zip(p_dist, q_dist, strict=True)]
            expected = sum(
                0.5 * x * math.log2(x / m)
                for dist in (p_dist, q_dist)
                for x, m in zip(dist, mixture, strict=True)
                if x
            )
            assert jensen_shannon_divergence(p, q)['value'] == pytest.approx(expected, abs=1e-12)
