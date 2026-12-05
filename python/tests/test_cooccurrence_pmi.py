from collections import Counter
import itertools
import json
import math
from pathlib import Path

from lipimala import cooccurrence_pmi
import pytest


def test_graph_pmi_shared():
    for c in json.loads(Path(__file__).with_name('cooccurrence-pmi.json').read_text()):
        r = cooccurrence_pmi(c['units'], c['window'])
        assert r['sampleCount'] == c['sample']
        assert r['kind'] == ('observed' if c['sample'] else 'unavailable')
        assert len(r['edges']) == len(c['edges'])
        for actual, expected in zip(r['edges'], c['edges'], strict=True):
            a, b, count, joint, x, y, value = expected
            assert (actual['source'], actual['target'], actual['pairCount']) == (a, b, count)
            pmi = actual['pmi']
            assert (pmi['jointCount'], pmi['xCount'], pmi['yCount']) == (joint, x, y)
            assert pmi['totalCount'] == c['sample']
            assert pmi['value'] == pytest.approx(value, abs=1e-12)


def test_exhaustive_oriented_events():
    for size in range(6):
        for units in itertools.product(('a', 'b', 'c'), repeat=size):
            for window in range(1, 4):
                r = cooccurrence_pmi(list(units), window)
                events = []
                for i, j in itertools.combinations(range(size), 2):
                    if j - i <= window:
                        events.extend([(units[i], units[j]), (units[j], units[i])])
                assert r['sampleCount'] == len(events)
                joint = Counter(events)
                marginal = Counter(a for a, _ in events)
                names = [n['unit'] for n in r['graph']['nodes']]
                for e in r['edges']:
                    a, b = names[e['source']], names[e['target']]
                    expected = math.log2(joint[a, b] * len(events) / (marginal[a] * marginal[b]))
                    assert e['pmi']['value'] == pytest.approx(expected, abs=1e-12)
