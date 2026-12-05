import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { weightedMeanVector } from '../src/index.js';
test('weighted vector means shared cases', () => {
    const cases = JSON.parse(readFileSync(new URL('./weighted-mean-vector.json', import.meta.url)));
    for (const c of cases) {
        const r = weightedMeanVector(c.vectors, c.weights);
        assert.equal(r.reason, c.reason);
        if (c.value === null) {
            assert.equal(r.value, null);
        } else {
            c.value.forEach((x, i) =>
                assert.ok(x === 0 ? r.value[i] === 0 : Math.abs(r.value[i] / x - 1) < 1e-12),
            );
        }
    }
    for (const [v, w] of [
        [[[1]], []],
        [
            [[1], [1, 2]],
            [1, 1],
        ],
        [[[true]], [1]],
        [[[1]], [-1]],
        [[[NaN]], [1]],
    ]) {
        assert.throws(() => weightedMeanVector(v, w));
    }
    assert.throws(() => weightedMeanVector([new Array(1)], [1]));
});
