import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { referencePercentileClip } from '../src/index.js';

test('reference percentile clipping uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./reference-percentile.json', import.meta.url)));
    for (const c of cases) {
        const r = referencePercentileClip(c.input, c.reference, c.lower, c.upper);
        assert.deepEqual([r.referenceMinimum, r.referenceMaximum], c.bounds, c.name);
        assert.equal(r.value, c.value, c.name);
        assert.equal(r.clipped, c.clipped, c.name);
        assert.equal(r.quantileMethod, 'type-7-linear');
    }
    for (const args of [
        [1, [], 0.1, 0.9],
        [1, [1], 0.9, 0.1],
        [1, [true], 0.1, 0.9],
        [NaN, [1], 0.1, 0.9],
    ]) {
        assert.throws(() => referencePercentileClip(...args));
    }
});
