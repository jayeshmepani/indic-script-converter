from fractions import Fraction
import itertools
import json
from pathlib import Path

from lipimala import cooccurrence_modularity
import pytest


def test_modularity_shared():
    cases = json.loads(Path(__file__).with_name('cooccurrence-modularity.json').read_text())
    for c in cases:
        r = cooccurrence_modularity(c['units'], c['window'], c['labels'])
        assert (
            r['value'] == pytest.approx(c['value'], abs=1e-12)
            if c['value'] is not None
            else r['value'] is None
        )
        assert len(r['communities']) == len(c['groups'])
        for g, v in zip(r['communities'], c['groups'], strict=True):
            assert [g['label'], g['nodeCount'], g['internalWeight'], g['weightedDegree']] == v[:4]
            assert (
                g['contribution'] == pytest.approx(v[4], abs=1e-12)
                if v[4] is not None
                else g['contribution'] is None
            )


def test_modularity_against_exact_adjacency_formula():
    for size in range(5):
        for units in itertools.product(('a', 'b', 'c'), repeat=size):
            n = len(set(units))
            for labels in itertools.product(range(2), repeat=n):
                r = cooccurrence_modularity(list(units), 1, list(labels))
                graph, m = r['graph'], r['totalEdgeWeight']
                if not m:
                    assert r['value'] is None
                    continue
                adj = [[0] * n for _ in range(n)]
                for edge in graph['edges']:
                    a, b, w = edge['source'], edge['target'], edge['count']
                    adj[a][b] += w
                    adj[b][a] += w
                degree = [sum(row) for row in adj]
                exact = sum(
                    Fraction(adj[i][j], 2 * m) - Fraction(degree[i] * degree[j], (2 * m) ** 2)
                    for i in range(n)
                    for j in range(n)
                    if labels[i] == labels[j]
                )
                assert r['value'] == pytest.approx(float(exact), abs=1e-12)


def test_invalid_labels():
    for labels in ([], [-1, 0], [0, True], [0, 9007199254740992]):
        with pytest.raises(ValueError):
            cooccurrence_modularity(['a', 'b'], 1, labels)
