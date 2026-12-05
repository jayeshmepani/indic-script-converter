import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { referenceZScore } from '../src/index.js';

test('reference z-score uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./reference-z-score.json', import.meta.url)));
    for (const c of cases) {
        const result = referenceZScore(c.value, c.mean, c.sd);
        assert.equal(result.kind, c.expected === null ? 'unavailable' : 'observed');
        if (c.expected === null) assert.equal(result.value, null);
        else assert.ok(Math.abs(result.value - c.expected) < 1e-14);
    }
    for (const bad of [true, null, NaN, Infinity]) assert.throws(() => referenceZScore(bad, 0, 1));
    assert.throws(() => referenceZScore(1, 0, -1));
});
