import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cooccurrenceAggregate } from '../src/index.js';

test('partition contraction shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./cooccurrence-aggregate.json', import.meta.url)),
    );
    for (const c of cases) {
        const r = cooccurrenceAggregate(c.units, c.window, c.labels);
        assert.deepEqual(
            r.nodes.map((n) => [n.label, n.memberNodeIds, n.tokenCount]),
            c.nodes,
            c.name,
        );
        assert.deepEqual(
            r.edges.map((e) => [e.source, e.target, e.count]),
            c.edges,
            c.name,
        );
        assert.deepEqual(r.nodeToAggregate, c.mapping);
        assert.equal(r.totalPairs, c.total);
        if (c.modularity === null) assert.equal(r.partitionModularity, null);
        else assert.ok(Math.abs(r.partitionModularity - c.modularity) < 1e-12);
    }
    assert.throws(() => cooccurrenceAggregate(['a', 'b'], 1, [0]));
});
