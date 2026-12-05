import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { weightedCohenKappa } from '../src/index.js';

test('weighted Cohen kappa uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./weighted-cohen-kappa.json', import.meta.url)));
    for (const entry of cases) {
        const result = weightedCohenKappa(entry.raterA, entry.raterB, entry.order, entry.weighting);
        for (const [key, expected] of Object.entries(entry.expected)) {
            if (typeof expected === 'number') {
                assert.equal(typeof result[key], 'number');
                assert.ok(Math.abs(result[key] - expected) < 1e-14, entry.name);
            } else {
                assert.equal(result[key], expected, entry.name);
            }
        }
        assert.deepEqual(result.categoryOrder, entry.order);
        assert.equal(result.weighting, entry.weighting);
        assert.equal(result.nominal.evaluatedItems, entry.evaluatedItems);
    }
});

test('weighted Cohen kappa rejects invalid scales', () => {
    assert.throws(() => weightedCohenKappa(['unknown'], ['low'], ['low', 'high'], 'linear'));
    assert.throws(() => weightedCohenKappa([], [], ['low', 'low'], 'linear'));
    assert.throws(() => weightedCohenKappa([], [], ['low', 'high'], 'other'));
});
