import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { transitionEntropy } from '../src/index.js';
test('first-order transition entropy shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./transition-entropy.json', import.meta.url)));
    for (const c of cases) {
        const r = transitionEntropy(c.counts);
        assert.deepEqual(r.rowTotals, c.rows);
        assert.deepEqual(r.startProportions, c.starts);
        assert.deepEqual(r.transitionProbabilities, c.prob);
        if (c.value === null) assert.equal(r.value, null);
        else assert.ok(Math.abs(r.value - c.value) < 1e-12);
    }
    for (const x of [[[1, 2]], [[-1]], [[true]], [[Number.MAX_SAFE_INTEGER + 1]]]) {
        assert.throws(() => transitionEntropy(x));
    }
});
