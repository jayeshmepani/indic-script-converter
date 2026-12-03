import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { cohenKappa } from '../src/index.js';

test('Cohen kappa uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./cohen-kappa.json', import.meta.url)));
    for (const entry of cases) {
        assert.deepEqual(cohenKappa(entry.raterA, entry.raterB), entry.expected, entry.name);
    }
});

test('Cohen kappa rejects invalid ratings', () => {
    assert.throws(() => cohenKappa(['a'], []));
    assert.throws(() => cohenKappa([null], [7]));
    assert.throws(() => cohenKappa(new Array(1), [null]));
});
