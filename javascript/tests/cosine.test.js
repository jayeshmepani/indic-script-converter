import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cosineSimilarity } from '../src/index.js';

test('cosine shared examples', () => {
    const cases = JSON.parse(readFileSync(new URL('./cosine.json', import.meta.url)));
    for (const item of cases) {
        const result = cosineSimilarity(item.left, item.right);
        assert.equal(result.dimension, item.left.length);
        if (item.value === null) {
            assert.equal(result.kind, 'unavailable');
            assert.equal(result.value, null);
        } else {
            assert.equal(result.kind, 'observed');
            assert.ok(Math.abs(result.value - item.value) <= 1e-14);
        }
    }
    assert.throws(() => cosineSimilarity([1], []), RangeError);
    assert.throws(() => cosineSimilarity([Infinity], [1]), RangeError);
    assert.throws(() => cosineSimilarity([true], [1]), TypeError);
});
