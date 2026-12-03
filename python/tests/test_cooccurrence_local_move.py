from fractions import Fraction
import itertools
import json
from pathlib import Path

from lipimala import cooccurrence_graph, cooccurrence_local_move
import pytest


def _reference(units, window, max_passes):
    graph = cooccurrence_graph(units, window)
    n, m = len(graph['nodes']), graph['totalPairs']
    labels = list(range(n))
    if not m:
        return labels, 0, 0, True, None, None
    adjacency = [set() for _ in range(n)]
    matrix = [[0] * n for _ in range(n)]
    for e in graph['edges']:
        a, b, w = e['source'], e['target'], e['count']
        matrix[a][b] += w
        matrix[b][a] += w
        if a != b:
            adjacency[a].add(b)
            adjacency[b].add(a)
    degrees = [sum(row) for row in matrix]

    def modularity(partition):
        return sum(
            Fraction(matrix[i][j], 2 * m) - Fraction(degrees[i] * degrees[j], (2 * m) ** 2)
            for i in range(n)
            for j in range(n)
            if partition[i] == partition[j]
        )

    initial = modularity(labels)
    moves, passes, converged = 0, 0, False
    for _ in range(max_passes):
        changed = False
        for node in range(n):
            source = labels[node]
            baseline = modularity(labels)
            best, best_gain = source, Fraction(0)
            for target in sorted({labels[x] for x in adjacency[node]} - {source}):
                trial = labels.copy()
                trial[node] = target
                gain = modularity(trial) - baseline
                if gain > best_gain:
                    best, best_gain = target, gain
            if best != source:
                labels[node] = best
                moves += 1
                changed = True
        passes += 1
        if not changed:
            converged = True
            break
    return labels, passes, moves, converged, float(initial), float(modularity(labels))


def test_local_move_shared():
    cases = json.loads(Path(__file__).with_name('cooccurrence-local-move.json').read_text())
    for c in cases:
        r = cooccurrence_local_move(c['units'], c['window'], c['maxPasses'])
        assert r['partition'] == c['partition'], c['name']
        assert (r['passes'], r['moveCount'], r['converged']) == (
            c['passes'],
            c['moves'],
            c['converged'],
        )
        for key in ('initialModularity', 'finalModularity'):
            if c[key] is None:
                assert r[key] is None
            else:
                assert r[key] == pytest.approx(c[key], abs=1e-12)


def test_local_moves_against_exact_modularity():
    for size in range(6):
        for units in itertools.product(('a', 'b', 'c'), repeat=size):
            for window in (1, 2):
                for limit in (1, 3):
                    expected = _reference(list(units), window, limit)
                    actual = cooccurrence_local_move(list(units), window, limit)
                    assert (
                        actual['partition'],
                        actual['passes'],
                        actual['moveCount'],
                        actual['converged'],
                    ) == expected[:4]
                    if expected[4] is not None:
                        assert actual['initialModularity'] == pytest.approx(expected[4], abs=1e-12)
                        assert actual['finalModularity'] == pytest.approx(expected[5], abs=1e-12)


def test_bad_limits():
    for limit in (0, -1, True, 1.5, 9007199254740992):
        with pytest.raises(ValueError):
            cooccurrence_local_move([], 1, limit)
