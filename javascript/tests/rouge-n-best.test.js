import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { rougeNBestReference } from '../src/index.js';

test('best-reference ROUGE-N uses shared vectors', () => {
    const cases = JSON.parse(readFileSync(new URL('./rouge-n-best.json', import.meta.url), 'utf8'));
    for (const item of cases) {
        assert.deepEqual(rougeNBestReference(item.candidate, item.references, item.n), item.result);
    }
    assert.throws(() => rougeNBestReference([], [], 0));
    assert.throws(() => rougeNBestReference([], new Array(1), 1));
});
