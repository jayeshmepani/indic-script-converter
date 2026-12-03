import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { aggregateFeatureUtilities } from '../src/index.js';

test('weighted aggregation uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./weighted-aggregation.json', import.meta.url)));
    for (const entry of cases) {
        assert.deepEqual(
            aggregateFeatureUtilities(entry.features, entry.mandatoryConstraints),
            entry.expected,
            entry.name,
        );
    }
});

test('weighted aggregation rejects invalid inputs', () => {
    for (const feature of [
        { kind: 'observed', weight: -1, value: 0.5 },
        { kind: 'observed', weight: 1, value: true },
        { kind: 'observed', weight: 1, value: NaN },
        { kind: 'unavailable', weight: 1, value: 0 },
        { kind: 'uncertain', weight: 1 },
    ]) {
        assert.throws(() => aggregateFeatureUtilities([feature]));
    }
    assert.throws(() => aggregateFeatureUtilities([], ['invalid']));
});
