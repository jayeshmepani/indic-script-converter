import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { referenceMinMax } from '../src/index.js';

test('reference min/max uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./reference-min-max.json', import.meta.url)));
    for (const entry of cases) {
        assert.deepEqual(
            referenceMinMax(entry.input, entry.minimum, entry.maximum),
            entry.expected,
            entry.name,
        );
    }
});

test('reference min/max rejects invalid bounds and values', () => {
    for (const values of [
        [1, 2, 0],
        [true, 0, 2],
        [1, NaN, 2],
        [1, 0, Infinity],
    ]) {
        assert.throws(() => referenceMinMax(...values));
    }
});
