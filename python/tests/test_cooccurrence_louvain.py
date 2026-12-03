import json
from pathlib import Path

from lipimala import cooccurrence_louvain, cooccurrence_modularity
import pytest


def test_louvain_shared():
    cases = json.loads(Path(__file__).with_name('cooccurrence-louvain.json').read_text())
    for c in cases:
        r = cooccurrence_louvain(c['units'], c['window'], c['maxPasses'], c['maxLevels'])
        assert r['partition'] == c['partition']
        assert r['levels'] == c['levels']
        assert r['converged'] == c['converged']
        assert (
            r['finalModularity']
            == cooccurrence_modularity(c['units'], c['window'], c['partition'])['value']
        )
        if r['initialModularity'] is not None:
            assert r['finalModularity'] >= r['initialModularity'] - 1e-12
    with pytest.raises(ValueError):
        cooccurrence_louvain(['a'], 1, 0, 1)
    with pytest.raises(ValueError):
        cooccurrence_louvain(['a'], 1, 1, 0)


def test_multilevel_against_exact_adjacency_reference():
    from fractions import Fraction
    from itertools import product

    from lipimala import cooccurrence_graph

    def exact_reference(units, window, max_passes, max_levels):
        graph = cooccurrence_graph(units, window)
        m = graph['totalPairs']
        n = len(graph['nodes'])
        original = list(range(n))
        edges = graph['edges']
        levels = []
        converged = not m
        for _ in range(max_levels if m else 0):
            matrix = [[0] * n for _ in range(n)]
            neighbors = [set() for _ in range(n)]
            for edge in edges:
                a, b, count = edge['source'], edge['target'], edge['count']
                matrix[a][b] += count
                matrix[b][a] += count
                if a != b:
                    neighbors[a].add(b)
                    neighbors[b].add(a)
            degree = list(map(sum, matrix))
            labels = list(range(n))
            moves = passes = 0
            done = False

            def modularity(assignment, matrix=matrix, degree=degree, n=n):
                return sum(
                    Fraction(matrix[i][j], 2 * m) - Fraction(degree[i] * degree[j], 4 * m * m)
                    for i in range(n)
                    for j in range(n)
                    if assignment[i] == assignment[j]
                )

            for _ in range(max_passes):
                changed = False
                for node in range(n):
                    source = labels[node]
                    base = modularity(labels)
                    best, best_gain = source, Fraction(0)
                    for candidate in sorted({labels[j] for j in neighbors[node]} - {source}):
                        trial = labels.copy()
                        trial[node] = candidate
                        gain = modularity(trial) - base
                        if gain > best_gain:
                            best, best_gain = candidate, gain
                    if best != source:
                        labels[node] = best
                        moves += 1
                        changed = True
                passes += 1
                if not changed:
                    done = True
                    break
            ids = {}
            mapping = []
            for label in labels:
                if label not in ids:
                    ids[label] = len(ids)
                mapping.append(ids[label])
            groups = len(ids)
            levels.append(
                {
                    'nodeCount': n,
                    'edgeCount': len(edges),
                    'passes': passes,
                    'moveCount': moves,
                    'converged': done,
                    'communityCount': groups,
                    'nodeToCommunity': mapping,
                }
            )
            original = [mapping[i] for i in original]
            if not done:
                break
            if groups == n:
                converged = True
                break
            reduced = [[0] * groups for _ in range(groups)]
            for i in range(n):
                for j in range(n):
                    reduced[mapping[i]][mapping[j]] += matrix[i][j]
            edges = []
            for i in range(groups):
                for j in range(i, groups):
                    count = reduced[i][j] // 2 if i == j else reduced[i][j]
                    if count:
                        edges.append({'source': i, 'target': j, 'count': count})
            n = groups
        return original, levels, converged

    for size in range(6):
        for units in product('abc', repeat=size):
            for window in (1, 2):
                for passes in (1, 3):
                    for depth in (1, 3):
                        result = cooccurrence_louvain(list(units), window, passes, depth)
                        assert (
                            result['partition'],
                            result['levels'],
                            result['converged'],
                        ) == exact_reference(list(units), window, passes, depth)
