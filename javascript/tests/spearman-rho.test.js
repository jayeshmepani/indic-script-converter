import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { spearmanRho } from '../src/index.js';

test('Spearman rho uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./spearman-rho.json', import.meta.url)));
    for (const item of cases) {
        const result = spearmanRho(item.x, item.y);
        assert.deepEqual(result.ranksX, item.ranksX);
        assert.deepEqual(result.ranksY, item.ranksY);
        assert.equal(result.excludedItems, item.excluded);
        assert.ok(result.value === null || (result.value >= -1 && result.value <= 1));
        if (item.value === null) assert.equal(result.value, null);
        else assert.ok(Math.abs(result.value - item.value) < 1e-14, item.name);
    }
});

test('Spearman rejects invalid observations', () => {
    for (const [x, y] of [
        [[1], []],
        [[null], [true]],
        [[Infinity], [1]],
        [new Array(1), [null]],
    ]) {
        assert.throws(() => spearmanRho(x, y));
    }
});
