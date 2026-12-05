import json
from pathlib import Path

from lipimala import transition_entropy
import pytest


def test_transition_entropy_shared():
    for c in json.loads(Path(__file__).with_name('transition-entropy.json').read_text()):
        r = transition_entropy(c['counts'])
        assert r['rowTotals'] == c['rows']
        assert r['startProportions'] == pytest.approx(c['starts'])
        assert r['transitionProbabilities'] == c['prob']
        if c['value'] is None:
            assert r['value'] is None
        else:
            assert r['value'] == pytest.approx(c['value'], abs=1e-12)
    for bad in ([[1, 2]], [[-1]], [[True]], [[9007199254740992]]):
        with pytest.raises(ValueError):
            transition_entropy(bad)


def test_sequences_against_independent_transition_events():
    from collections import Counter
    from itertools import pairwise, product
    from math import log2

    for size in range(2, 8):
        for sequence in product(range(2), repeat=size):
            pairs = list(pairwise(sequence))
            events = Counter(pairs)
            outgoing = Counter(x for x, _ in pairs)
            matrix = [[events[i, j] for j in range(2)] for i in range(2)]
            expected = -sum(log2(events[x, y] / outgoing[x]) for x, y in pairs) / len(pairs)
            assert transition_entropy(matrix)['value'] == pytest.approx(expected, abs=1e-12)
