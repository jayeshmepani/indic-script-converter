from fractions import Fraction
import itertools
import json
from pathlib import Path

from lipimala import cooccurrence_aggregate
import pytest


def test_aggregate_shared():
    cases = json.loads(Path(__file__).with_name('cooccurrence-aggregate.json').read_text())
    for c in cases:
        r = cooccurrence_aggregate(c['units'], c['window'], c['labels'])
        assert [[n['label'], n['memberNodeIds'], n['tokenCount']] for n in r['nodes']] == c['nodes']
        assert [[e['source'], e['target'], e['count']] for e in r['edges']] == c['edges']
        assert r['nodeToAggregate'] == c['mapping']
        assert r['totalPairs'] == c['total']
        if c['modularity'] is None:
            assert r['partitionModularity'] is None
        else:
            assert r['partitionModularity'] == pytest.approx(c['modularity'], abs=1e-12)


def test_aggregate_preserves_modularity_and_weight():
    for size in range(6):
        for units in itertools.product(('a', 'b', 'c'), repeat=size):
            n = len(set(units))
            for labels in itertools.product(range(2), repeat=n):
                r = cooccurrence_aggregate(list(units), 1, list(labels))
                m = r['totalPairs']
                assert sum(e['count'] for e in r['edges']) == m
                assert sum(node['tokenCount'] for node in r['nodes']) == size
                if not m:
                    assert r['partitionModularity'] is None
                    continue
                degree = [0] * len(r['nodes'])
                internal = [0] * len(r['nodes'])
                for e in r['edges']:
                    a, b, w = e['source'], e['target'], e['count']
                    degree[a] += w
                    degree[b] += w
                    if a == b:
                        internal[a] += w
                exact = sum(
                    Fraction(internal[i], m) - Fraction(degree[i] ** 2, (2 * m) ** 2)
                    for i in range(len(degree))
                )
                assert r['partitionModularity'] == pytest.approx(float(exact), abs=1e-12)
