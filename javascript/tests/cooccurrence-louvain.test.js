import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cooccurrenceLouvain, cooccurrenceModularity } from '../src/index.js';

test('multilevel local moves and contraction shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./cooccurrence-louvain.json', import.meta.url)));
    for (const c of cases) {
        const r = cooccurrenceLouvain(c.units, c.window, c.maxPasses, c.maxLevels);
        assert.deepEqual(r.partition, c.partition, c.name);
        assert.deepEqual(r.levels, c.levels, c.name);
        assert.equal(r.converged, c.converged, c.name);
        assert.equal(
            r.finalModularity,
            cooccurrenceModularity(c.units, c.window, c.partition).value,
        );
        if (r.initialModularity !== null) {
            assert.ok(r.finalModularity >= r.initialModularity - 1e-12);
        }
    }
    assert.throws(() => cooccurrenceLouvain(['a'], 1, 0, 1));
    assert.throws(() => cooccurrenceLouvain(['a'], 1, 1, 0));
});
