import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { binaryClassificationMetrics } from '../src/index.js';

test('binary classification uses shared vectors', () => {
    const cases = JSON.parse(
        readFileSync(new URL('./binary-classification.json', import.meta.url), 'utf8'),
    );
    for (const item of cases) {
        assert.deepEqual(binaryClassificationMetrics(item.expected, item.predicted), item.result);
    }
    assert.throws(() => binaryClassificationMetrics([true], []), RangeError);
    assert.throws(() => binaryClassificationMetrics([1], [true]), TypeError);
    assert.throws(() => binaryClassificationMetrics(new Array(1), [true]), TypeError);
});
