import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { adjustPValues } from '../src/index.js';

test('p-value adjustments use shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./multiple-testing.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) {
        const result = adjustPValues(item.values, item.method);
        assert.equal(result.familySize, item.values.length);
        assert.equal(result.method, item.method);
        if (item.expected === null) {
            assert.equal(result.kind, 'unavailable');
            assert.equal(result.value, null);
        } else {
            assert.equal(result.kind, 'observed');
            result.value.forEach((x, i) => assert.ok(Math.abs(x - item.expected[i]) < 1e-14));
        }
    }
    for (const bad of [-0.1, 1.1, NaN, Infinity, true, null]) {
        assert.throws(() => adjustPValues([bad], 'bonferroni'));
    }
    assert.throws(() => adjustPValues(new Array(1), 'bonferroni'));
    assert.throws(() => adjustPValues([0.5], 'unknown'));
});
