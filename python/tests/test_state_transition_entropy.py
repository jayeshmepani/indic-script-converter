import json
from pathlib import Path

from lipimala import transition_entropy_from_states
import pytest


def test_shared():
    for c in json.loads(Path(__file__).with_name('state-transition-entropy.json').read_text()):
        r = transition_entropy_from_states(c['units'])
        assert r['states'] == c['states']
        assert r['edges'] == c['edges']
        if c['value'] is None:
            assert r['value'] is None
        else:
            assert r['value'] == pytest.approx(c['value'], abs=1e-12)
    for bad in ([1], ['\ud800']):
        with pytest.raises((ValueError, TypeError)):
            transition_entropy_from_states(bad)


def test_sequences_against_matrix_and_sparse_scale():
    from itertools import product

    from lipimala import transition_entropy

    for size in range(7):
        for units in product(('a', 'b', 'c'), repeat=size):
            r = transition_entropy_from_states(list(units))
            count = len(r['states'])
            matrix = [[0] * count for _ in range(count)]
            for edge in r['edges']:
                matrix[edge['source']][edge['target']] = edge['count']
            comparison = transition_entropy(matrix)
            assert r['totalCount'] == comparison['totalCount']
            assert [s['outgoingCount'] for s in r['states']] == comparison['rowTotals']
            if r['value'] is None:
                assert comparison['value'] is None
            else:
                assert r['value'] == pytest.approx(comparison['value'], abs=1e-12)
    sparse = transition_entropy_from_states([str(i) for i in range(4000)])
    assert len(sparse['states']) == 4000
    assert len(sparse['edges']) == 3999
    assert sparse['value'] == 0
