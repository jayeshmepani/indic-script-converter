import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { boundaryMetrics } from '../src/index.js';

test('boundary metrics use shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./boundary-metrics.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) {
        assert.deepEqual(boundaryMetrics(item.reference, item.predicted), item.result);
    }
    for (const offsets of [[1, 1], [-1], [true], [9007199254740992], new Array(1)]) {
        assert.throws(() => boundaryMetrics(offsets, []), RangeError);
    }
    assert.throws(() => boundaryMetrics(null, []), TypeError);
});
