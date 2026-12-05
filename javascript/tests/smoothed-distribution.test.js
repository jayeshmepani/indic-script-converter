import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { smoothedDistribution } from '../src/index.js';
test('smoothed distribution shared cases', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./smoothed-distribution.json', import.meta.url)),
    );
    for (const c of cases) {
        const r = smoothedDistribution(c.weights, c.alpha);
        assert.equal(r.kind, c.kind);
        assert.equal(r.reason, c.reason);
        assert.deepEqual(r.underflowIndices, c.underflow);
        for (let i = 0; i < c.prob.length; i++) {
            const v = c.prob[i];
            if (v === null) assert.equal(r.probabilities[i], null);
            else if (v < 1e-300) assert.equal(r.probabilities[i], v);
            else assert.ok(Math.abs(r.probabilities[i] - v) < 1e-12);
        }
    }
    for (const [w, a] of [
        [[-1], 0],
        [[true], 0],
        [[1], -1],
        [[NaN], 0],
        [[1], Infinity],
        [new Array(1), 0],
    ]) {
        assert.throws(() => smoothedDistribution(w, a));
    }
});
