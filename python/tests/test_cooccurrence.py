import json
from pathlib import Path

from lipimala import cooccurrence_degrees, cooccurrence_graph
import pytest


def test_graph_shared():
    for c in json.loads(Path(__file__).with_name('cooccurrence.json').read_text()):
        r = cooccurrence_graph(c['units'], c['window'])
        assert [[n['unit'], n['count']] for n in r['nodes']] == c['nodes']
        assert [[e['source'], e['target'], e['count']] for e in r['edges']] == c['edges']
        assert r['totalPairs'] == c['total']
        assert r['directed'] is False
        degrees = cooccurrence_degrees(c['units'], c['window'])
        assert [[n['degree'], n['weightedDegree']] for n in degrees['nodes']] == c['degrees']
        assert degrees['graph'] == r
        assert degrees['selfLoopContribution'] == 2


def test_graph_invalid():
    for width in (0, -1, 1.5, True, 9007199254740992):
        with pytest.raises(ValueError):
            cooccurrence_graph([], width)
    with pytest.raises(TypeError):
        cooccurrence_graph(['a', 1], 1)
    with pytest.raises(ValueError):
        cooccurrence_graph(['\ud800'], 1)


def test_all_small_graphs_against_position_combinations():
    from collections import Counter
    import itertools

    for size in range(6):
        for units in itertools.product(('a', 'b', 'c'), repeat=size):
            for width in range(1, 5):
                result = cooccurrence_graph(list(units), width)
                ids = {node['unit']: node['id'] for node in result['nodes']}
                pairs = Counter(
                    tuple(sorted((ids[units[i]], ids[units[j]])))
                    for i, j in itertools.combinations(range(size), 2)
                    if j - i <= width
                )
                actual = {
                    (edge['source'], edge['target']): edge['count'] for edge in result['edges']
                }
                assert actual == pairs
                assert result['totalPairs'] == sum(pairs.values())
                nodes = cooccurrence_degrees(list(units), width)['nodes']
                assert sum(x['degree'] for x in nodes) == 2 * len(pairs)
                assert sum(x['weightedDegree'] for x in nodes) == 2 * sum(pairs.values())
