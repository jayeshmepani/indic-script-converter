import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mutualInformation } from '../src/index.js';
test('mutual information shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./mutual-information.json', import.meta.url)));
    for (const c of cases) {
        const result = mutualInformation(c.counts);
        assert.deepEqual(result.rowTotals, c.rows);
        assert.deepEqual(result.columnTotals, c.columns);
        assert.equal(result.kind, c.value === null ? 'unavailable' : 'observed');
        if (c.value === null) assert.equal(result.value, null);
        else assert.ok(Math.abs(result.value - c.value) < 1e-12);
    }
    for (const x of [[[1], [1, 2]], [[-1]], [[true]], [[Number.MAX_SAFE_INTEGER, 1]]]) {
        assert.throws(() => mutualInformation(x));
    }
});
