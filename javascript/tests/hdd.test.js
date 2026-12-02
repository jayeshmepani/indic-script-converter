import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { hdD } from '../src/index.js';

test('HD-D shared examples', () => {
    const cases = JSON.parse(readFileSync(new URL('./hdd.json', import.meta.url)));
    for (const item of cases) {
        const actual = hdD(item.tokens, item.sampleSize);
        assert.equal(actual.tokenCount, item.n);
        assert.equal(actual.typeCount, item.v);
        assert.equal(actual.sampleSize, item.sampleSize);
        assert.equal(actual.kind, item.value === null ? 'unavailable' : 'observed');
        if (item.value === null) {
            assert.equal(actual.value, null);
            assert.equal(actual.expectedTypes, null);
        } else {
            assert.ok(Math.abs(actual.value - item.value) < 1e-14);
            assert.ok(Math.abs(actual.expectedTypes - item.expected) < 1e-14);
        }
    }
    for (const d of [0, -1, 1.5, true, 9007199254740992]) {
        assert.throws(() => hdD(['a'], d), RangeError);
    }
    assert.throws(() => hdD(['a', 2], 1), TypeError);
});
