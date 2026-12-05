import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cooccurrencePmi } from '../src/index.js';

test('symmetric oriented graph PMI shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./cooccurrence-pmi.json', import.meta.url)));
    for (const c of cases) {
        const r = cooccurrencePmi(c.units, c.window);
        assert.equal(r.sampleCount, c.sample, c.name);
        assert.equal(r.kind, c.sample ? 'observed' : 'unavailable');
        assert.equal(r.edges.length, c.edges.length);
        for (let i = 0; i < c.edges.length; i++) {
            const [a, b, count, joint, x, y, value] = c.edges[i],
                edge = r.edges[i],
                p = edge.pmi;
            assert.deepEqual([edge.source, edge.target, edge.pairCount], [a, b, count]);
            assert.deepEqual(
                [p.jointCount, p.xCount, p.yCount, p.totalCount],
                [joint, x, y, c.sample],
            );
            assert.ok(Math.abs(p.value - value) < 1e-12, c.name);
        }
    }
});
