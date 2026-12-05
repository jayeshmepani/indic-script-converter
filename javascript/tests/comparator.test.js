import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { comparatorNovelty } from '../src/index.js';

test('comparator novelty shared examples', () => {
    const cases = JSON.parse(readFileSync(new URL('./comparator.json', import.meta.url)));
    for (const item of cases) {
        const result = comparatorNovelty(item.target, item.comparators);
        assert.equal(result.kind, item.kind);
        assert.equal(result.reason, item.reason);
        assert.equal(result.comparatorCount, item.comparators.length);
        for (const [key, expected] of [
            ['maximumSimilarity', 'maximum'],
            ['rawDistance', 'raw'],
            ['boundedNovelty', 'bounded'],
        ]) {
            if (item[expected] === null) {
                assert.equal(result[key], null);
            } else {
                assert.ok(Math.abs(result[key] - item[expected]) <= 1e-14);
            }
        }
    }
    assert.throws(() => comparatorNovelty([1], [[1, 2]]), RangeError);
    assert.throws(() => comparatorNovelty([1], [null]), TypeError);
});
