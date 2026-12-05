import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { likelihoodRatioG2 as g2 } from '../src/index.js';

test('G² shared tables and invalid counts', () => {
    const cases = JSON.parse(readFileSync(new URL('./g2.json', import.meta.url)));
    for (const c of cases) {
        const r = g2(...c.counts);
        if (c.value === null) {
            assert.equal(r.value, null, c.name);
        } else {
            assert.ok(
                Math.abs(r.value - c.value) <= Math.max(1e-20, Math.abs(c.value) * 1e-10),
                c.name,
            );
        }
        assert.equal(r.degenerate, c.degenerate);
        assert.deepEqual(r.observed, [c.counts.slice(0, 2), c.counts.slice(2)]);
    }
    for (const c of [
        [-1, 0, 0, 0],
        [9007199254740992, 0, 0, 0],
        [9007199254740991, 1, 0, 0],
        [1.5, 1, 1, 1],
        [true, 1, 1, 1],
    ]) {
        assert.throws(() => g2(...c));
    }
});
