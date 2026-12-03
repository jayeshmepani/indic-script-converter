import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cooccurrenceModularity } from '../src/index.js';

test('weighted modularity shared cases and invalid labels', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./cooccurrence-modularity.json', import.meta.url)),
    );
    for (const c of cases) {
        const r = cooccurrenceModularity(c.units, c.window, c.labels);
        if (c.value === null) assert.equal(r.value, null, c.name);
        else assert.ok(Math.abs(r.value - c.value) < 1e-12, c.name);
        assert.equal(r.communities.length, c.groups.length);
        for (let i = 0; i < c.groups.length; i++) {
            const g = r.communities[i],
                v = c.groups[i];
            assert.deepEqual(
                [g.label, g.nodeCount, g.internalWeight, g.weightedDegree],
                v.slice(0, 4),
            );
            if (v[4] === null) assert.equal(g.contribution, null);
            else assert.ok(Math.abs(g.contribution - v[4]) < 1e-12);
        }
    }
    for (const labels of [[], [-1, 0], [0, true], [0, 9007199254740992]]) {
        assert.throws(() => cooccurrenceModularity(['a', 'b'], 1, labels));
    }
});
