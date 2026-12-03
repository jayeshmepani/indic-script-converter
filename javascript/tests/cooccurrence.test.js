import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cooccurrenceDegrees, cooccurrenceGraph } from '../src/index.js';

test('shared undirected window cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./cooccurrence.json', import.meta.url)));
    for (const c of cases) {
        const r = cooccurrenceGraph(c.units, c.window);
        assert.deepEqual(
            r.nodes.map((n) => [n.unit, n.count]),
            c.nodes,
            c.name,
        );
        assert.deepEqual(
            r.edges.map((e) => [e.source, e.target, e.count]),
            c.edges,
            c.name,
        );
        assert.equal(r.totalPairs, c.total, c.name);
        assert.equal(r.directed, false);
        const d = cooccurrenceDegrees(c.units, c.window);
        assert.deepEqual(
            d.nodes.map((n) => [n.degree, n.weightedDegree]),
            c.degrees,
        );
        assert.deepEqual(d.graph, r);
        assert.equal(d.selfLoopContribution, 2);
    }
    for (const w of [0, -1, 1.5, true, 9007199254740992]) {
        assert.throws(() => cooccurrenceGraph([], w));
    }
    assert.throws(() => cooccurrenceGraph(['a', 1], 1));
    assert.throws(() => cooccurrenceGraph(['\ud800'], 1));
});
