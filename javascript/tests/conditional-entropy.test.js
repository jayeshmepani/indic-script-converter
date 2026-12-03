import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { conditionalEntropy } from '../src/index.js';
test('conditional entropy shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./conditional-entropy.json', import.meta.url)));
    for (const c of cases) {
        const r = conditionalEntropy(c.counts);
        assert.deepEqual(r.rowTotals, c.rows);
        if (c.value === null) assert.equal(r.value, null);
        else assert.ok(Math.abs(r.value - c.value) < 1e-12);
    }
    const sparse = new Array(2);
    sparse[1] = [1];
    assert.throws(() => conditionalEntropy(sparse));
    for (const x of [[[1], [1, 2]], [[-1]], [[true]], [[Number.MAX_SAFE_INTEGER, 1]]]) {
        assert.throws(() => conditionalEntropy(x));
    }
});
