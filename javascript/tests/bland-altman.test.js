import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { blandAltman } from '../src/index.js';

test('Bland–Altman uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./bland-altman.json', import.meta.url)));
    for (const item of cases) {
        const result = blandAltman(item.x, item.y);
        assert.equal(result.excludedItems, item.excluded);
        assert.deepEqual(result.points, item.points);
        if (item.value === null) {
            assert.equal(result.value, null);
        } else {
            for (const [key, value] of Object.entries(item.value)) {
                assert.ok(Math.abs(result.value[key] - value) < 1e-14, item.name);
            }
        }
    }
});

test('Bland–Altman rejects invalid observations', () => {
    for (const [x, y] of [
        [[1], []],
        [[null], [true]],
        [[Infinity], [1]],
        [new Array(1), [null]],
    ]) {
        assert.throws(() => blandAltman(x, y));
    }
});
