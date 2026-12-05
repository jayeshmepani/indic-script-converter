import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cooccurrenceClustering } from '../src/index.js';

test('unweighted clustering shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./cooccurrence-clustering.json', import.meta.url)),
    );
    for (const c of cases) {
        const r = cooccurrenceClustering(c.units, c.window);
        assert.deepEqual(
            r.nodes.map((n) => n.neighborCount),
            c.neighbors,
            c.name,
        );
        assert.deepEqual(
            r.nodes.map((n) => n.closedPairs),
            c.closed,
            c.name,
        );
        assert.deepEqual(
            r.nodes.map((n) => n.possiblePairs),
            c.possible,
            c.name,
        );
        assert.deepEqual(
            r.nodes.map((n) => n.value),
            c.values,
            c.name,
        );
        assert.equal(r.weighting, 'unweighted');
        assert.equal(r.selfLoops, 'excluded');
    }
});
