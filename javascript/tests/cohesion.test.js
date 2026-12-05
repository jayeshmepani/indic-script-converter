import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { adjacentCohesion } from '../src/index.js';

test('adjacent cohesion shared examples', () => {
    const cases = JSON.parse(readFileSync(new URL('./cohesion.json', import.meta.url)));
    for (const item of cases) {
        const result = adjacentCohesion(item.vectors);
        assert.equal(result.kind, item.kind);
        assert.equal(result.reason, item.reason);
        assert.equal(result.denominator, item.denominator);
        for (const key of ['value', 'numerator']) {
            if (item[key] === null) {
                assert.equal(result[key], null);
            } else {
                assert.ok(Math.abs(result[key] - item[key]) <= 1e-14);
            }
        }
    }
    assert.throws(() => adjacentCohesion([[1], [1, 2]]), RangeError);
    assert.throws(() => adjacentCohesion([null]), TypeError);
});
