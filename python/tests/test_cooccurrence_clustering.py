import itertools
import json
from pathlib import Path

from lipimala import cooccurrence_clustering


def test_clustering_shared():
    for c in json.loads(Path(__file__).with_name('cooccurrence-clustering.json').read_text()):
        result = cooccurrence_clustering(c['units'], c['window'])
        nodes = result['nodes']
        assert [n['neighborCount'] for n in nodes] == c['neighbors']
        assert [n['closedPairs'] for n in nodes] == c['closed']
        assert [n['possiblePairs'] for n in nodes] == c['possible']
        assert [n['value'] for n in nodes] == c['values']
        assert result['weighting'] == 'unweighted'
        assert result['selfLoops'] == 'excluded'


def test_small_graphs_against_distinct_neighbor_combinations():
    for size in range(6):
        for units in itertools.product(('a', 'b', 'c'), repeat=size):
            for width in range(1, 4):
                result = cooccurrence_clustering(list(units), width)
                graph = result['graph']
                edge_set = {
                    (e['source'], e['target']) for e in graph['edges'] if e['source'] != e['target']
                }
                for node in result['nodes']:
                    v = node['id']
                    neighbors = [
                        i for i in range(len(graph['nodes'])) if tuple(sorted((v, i))) in edge_set
                    ]
                    closed = sum(
                        tuple(sorted(p)) in edge_set for p in itertools.combinations(neighbors, 2)
                    )
                    possible = len(neighbors) * (len(neighbors) - 1) // 2
                    assert node['closedPairs'] == closed
                    assert node['possiblePairs'] == possible
                    assert node['value'] == (closed / possible if possible else None)
